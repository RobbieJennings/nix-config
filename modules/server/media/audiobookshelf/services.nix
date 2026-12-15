{
  flake.modules.nixos.audiobookshelf-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.audiobookshelf = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Audiobookshelf";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 13378;
          description = "MetalLB port for Audiobookshelf";
        };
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
              ports.audiobookshelf-http = {
                port = 9095;
                exposedPort = 80;
                expose = {
                  default = false;
                  audiobookshelf = true;
                };
              };
              service.additionalServices.audiobookshelf.spec.type = "ClusterIP";
            };
            manifests.audiobookshelf.content = [
              {
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "audiobookshelf-lb";
                  namespace = "media";
                  annotations = {
                    "metallb.io/address-pool" = "default";
                    "metallb.io/allow-shared-ip" = "media";
                  };
                };
                spec = {
                  type = "LoadBalancer";
                  loadBalancerIP = config.media-server.audiobookshelf.loadBalancerIP;
                  selector = {
                    app = "audiobookshelf";
                  };
                  ports = [
                    {
                      name = "http";
                      port = config.media-server.audiobookshelf.loadBalancerPort;
                      targetPort = 80;
                      protocol = "TCP";
                    }
                  ];
                };
              }
              {
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "audiobookshelf";
                  namespace = "media";
                };
                spec = {
                  type = "ClusterIP";
                  selector = {
                    app = "audiobookshelf";
                  };
                  ports = [
                    {
                      name = "http";
                      port = 80;
                      targetPort = 80;
                      protocol = "TCP";
                    }
                  ];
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
                  entryPoints = [ "audiobookshelf-http" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.audiobookshelf.host}`)";
                      kind = "Rule";
                      # middlewares = [ { name = "your-middleware"; } ];
                      services = [
                        {
                          name = "audiobookshelf";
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
                  name = "audiobookshelf";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-audiobookshelf";
                  groups = [ { name = "All"; } ];
                };
              }
            ];
          };
    };
}
