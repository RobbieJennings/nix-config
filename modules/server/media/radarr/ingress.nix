{
  flake.modules.nixos.radarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.radarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "radarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Radarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.radarr.enable) {
        traefikHelmValues = {
          ports.radarr-https = {
            port = 9201;
            exposedPort = 443;
            expose = {
              default = false;
              radarr = true;
            };
          };
          service.additionalServices.radarr.spec.type = "ClusterIP";
        };
        manifests.radarr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "radarr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "radarr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.radarr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "radarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "radarr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.radarr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "radarr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "radarr-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "radarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-radarr";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
