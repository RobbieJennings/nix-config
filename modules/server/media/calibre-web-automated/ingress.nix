{
  flake.modules.nixos.calibre-web-automated-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.calibre-web-automated = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "calibre-web-automated.${config.netbird-operator.dnsZone}";
          description = "Hostname for Calibre-Web-Automated";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.calibre-web-automated.enable)
          {
            traefikHelmValues = {
              ports.calibre-web-automated-http = {
                port = 9097;
                exposedPort = 80;
                expose = {
                  default = false;
                  calibre-web-automated = true;
                };
              };
              service.additionalServices.calibre-web-automated.spec.type = "ClusterIP";
            };
            manifests.calibre-web-automated.content = [
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "calibre-web-automated";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "calibre-web-automated-http" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.calibre-web-automated.host}`)";
                      kind = "Rule";
                      # middlewares = [ { name = "your-middleware"; } ];
                      services = [
                        {
                          name = "calibre-web-automated";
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
                  name = "calibre-web-automated";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-calibre-web-automated";
                  groups = [ { name = "All"; } ];
                };
              }
            ];
          };
    };
}
