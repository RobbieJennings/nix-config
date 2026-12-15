{
  flake.modules.nixos.shelfmark-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.shelfmark = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Shelfmark";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8084;
          description = "MetalLB port for Shelfmark";
        };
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
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "shelfmark-lb";
                  namespace = "media";
                  annotations = {
                    "metallb.io/address-pool" = "default";
                    "metallb.io/allow-shared-ip" = "media";
                  };
                };
                spec = {
                  type = "LoadBalancer";
                  loadBalancerIP = config.media-server.shelfmark.loadBalancerIP;
                  selector = {
                    app = "shelfmark";
                  };
                  ports = [
                    {
                      name = "http";
                      port = config.media-server.shelfmark.loadBalancerPort;
                      targetPort = 8084;
                      protocol = "TCP";
                    }
                  ];
                };
              }
              {
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "shelfmark";
                  namespace = "media";
                };
                spec = {
                  type = "ClusterIP";
                  selector = {
                    app = "shelfmark";
                  };
                  ports = [
                    {
                      name = "http";
                      port = 80;
                      targetPort = 8084;
                      protocol = "TCP";
                    }
                  ];
                };
              }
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
