{
  flake.modules.nixos.seerr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.seerr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "seerr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Seerr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.seerr.enable) {
        traefikHelmValues = {
          ports.seerr-https = {
            port = 9202;
            exposedPort = 443;
            expose = {
              default = false;
              seerr = true;
            };
          };
          service.additionalServices.seerr.spec.type = "ClusterIP";
        };
        manifests.seerr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "seerr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "seerr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.seerr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "seerr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "seerr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.seerr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "seerr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "seerr-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "seerr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-seerr";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
