{
  flake.modules.nixos.audiobookshelf-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.audiobookshelf = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "audiobookshelf.${config.netbird-operator.dnsZone}";
          description = "Hostname for Audiobookshelf";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.audiobookshelf.enable)
          {
            traefikHelmValues = {
              ports.audiobookshelf-https = {
                port = 9095;
                exposedPort = 443;
                expose = {
                  default = false;
                  audiobookshelf = true;
                };
              };
              service.additionalServices.audiobookshelf.spec.type = "ClusterIP";
            };
            manifests.audiobookshelf.content = [
              {
                apiVersion = "cert-manager.io/v1";
                kind = "Certificate";
                metadata = {
                  name = "audiobookshelf-tls";
                  namespace = "media";
                };
                spec = {
                  secretName = "audiobookshelf-tls";
                  issuerRef = {
                    name = "letsencrypt-cloudflare";
                    kind = "ClusterIssuer";
                    group = "cert-manager.io";
                  };
                  dnsNames = [ config.media-server.audiobookshelf.host ];
                };
              }
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "audiobookshelf";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "audiobookshelf-https" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.audiobookshelf.host}`)";
                      kind = "Rule";
                      middlewares = [ ];
                      services = [
                        {
                          name = "audiobookshelf";
                          port = 80;
                        }
                      ];
                    }
                  ];
                  tls.secretName = "audiobookshelf-tls";
                };
              }
              {
                apiVersion = "netbird.io/v1alpha1";
                kind = "NetworkResource";
                metadata = {
                  name = "audiobookshelf";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-audiobookshelf";
                  groups = [ { name = "Homelab"; } ];
                };
              }
            ];
          };
    };
}
