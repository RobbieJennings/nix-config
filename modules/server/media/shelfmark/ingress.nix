{
  flake.modules.nixos.shelfmark-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.shelfmark = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "shelfmark.${config.netbird-operator.dnsZone}";
          description = "Hostname for Shelfmark";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.shelfmark.enable)
          {
            traefikHelmValues = {
              ports.shelfmark-http = {
                port = 9203;
                exposedPort = 80;
                expose = {
                  default = false;
                  shelfmark = true;
                };
              };
              service.additionalServices.shelfmark.spec.type = "ClusterIP";
            };
            manifests.shelfmark.content = [
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "shelfmark";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "shelfmark-http" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.shelfmark.host}`)";
                      kind = "Rule";
                      # middlewares = [ { name = "your-middleware"; } ];
                      services = [
                        {
                          name = "shelfmark";
                          port = 80;
                        }
                      ];
                    }
                  ];
                  # tls.secretName = "your-secret-name";
                };
              }
              {
                apiVersion = "netbird.io/v1alpha1";
                kind = "NetworkResource";
                metadata = {
                  name = "shelfmark";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-shelfmark";
                  groups = [ { name = "All"; } ];
                };
              }
            ];
          };
    };
}
