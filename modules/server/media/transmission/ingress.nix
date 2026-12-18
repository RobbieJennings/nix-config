{
  flake.modules.nixos.transmission-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.transmission = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "transmission.${config.netbird-operator.dnsZone}";
          description = "Hostname for Transmission";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.transmission.enable)
          {
            traefikHelmValues = {
              ports.transmission-http = {
                port = 9205;
                exposedPort = 80;
                expose = {
                  default = false;
                  transmission = true;
                };
              };
              service.additionalServices.transmission.spec.type = "ClusterIP";
            };
            manifests.transmission.content = [
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "transmission";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "transmission-http" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.transmission.host}`)";
                      kind = "Rule";
                      # middlewares = [ { name = "your-middleware"; } ];
                      services = [
                        {
                          name = "transmission";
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
                  name = "transmission";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-transmission";
                  groups = [ { name = "All"; } ];
                };
              }
            ];
          };
    };
}
