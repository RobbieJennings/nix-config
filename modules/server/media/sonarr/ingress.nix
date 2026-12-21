{
  flake.modules.nixos.sonarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.sonarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "sonarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Sonarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.sonarr.enable) {
        traefikHelmValues = {
          ports.sonarr-https = {
            port = 9204;
            exposedPort = 443;
            expose = {
              default = false;
              sonarr = true;
            };
          };
          service.additionalServices.sonarr.spec.type = "ClusterIP";
        };
        manifests.sonarr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "sonarr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "sonarr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.sonarr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "sonarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "sonarr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.sonarr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "sonarr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "sonarr-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "sonarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-sonarr";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
