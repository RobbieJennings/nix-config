{
  flake.modules.nixos.calibre-web-automated-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.calibre-web-automated = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Calibre-Web-Automated";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8083;
          description = "MetalLB port for Calibre-Web-Automated";
        };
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
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "calibre-web-automated-lb";
                  namespace = "media";
                  annotations = {
                    "metallb.io/address-pool" = "default";
                    "metallb.io/allow-shared-ip" = "media";
                  };
                };
                spec = {
                  type = "LoadBalancer";
                  loadBalancerIP = config.media-server.calibre-web-automated.loadBalancerIP;
                  selector = {
                    app = "calibre-web-automated";
                  };
                  ports = [
                    {
                      name = "http";
                      port = config.media-server.calibre-web-automated.loadBalancerPort;
                      targetPort = 8083;
                      protocol = "TCP";
                    }
                  ];
                };
              }
              {
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "calibre-web-automated";
                  namespace = "media";
                };
                spec = {
                  type = "ClusterIP";
                  selector = {
                    app = "calibre-web-automated";
                  };
                  ports = [
                    {
                      name = "http";
                      port = 80;
                      targetPort = 8083;
                      protocol = "TCP";
                    }
                  ];
                };
              }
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
