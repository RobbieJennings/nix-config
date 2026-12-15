{
  flake.modules.nixos.transmission-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.transmission = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Transmission";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 9091;
          description = "MetalLB port for Transmission";
        };
        loadBalancerPeerPort = lib.mkOption {
          type = lib.types.int;
          default = 51413;
          description = "MetalLB port for Transmission peers";
        };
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
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "transmission-lb";
                  namespace = "media";
                  annotations = {
                    "metallb.io/address-pool" = "default";
                    "metallb.io/allow-shared-ip" = "media";
                  };
                };
                spec = {
                  type = "LoadBalancer";
                  loadBalancerIP = config.media-server.transmission.loadBalancerIP;
                  selector = {
                    app = "transmission";
                  };
                  ports = [
                    {
                      name = "http";
                      port = config.media-server.transmission.loadBalancerPort;
                      targetPort = 9091;
                    }
                    {
                      name = "peer";
                      port = config.media-server.transmission.loadBalancerPeerPort;
                      targetPort = 51413;
                      protocol = "TCP";
                    }
                    {
                      name = "peer-udp";
                      port = config.media-server.transmission.loadBalancerPeerPort;
                      targetPort = 51413;
                      protocol = "UDP";
                    }
                  ];
                };
              }
              {
                apiVersion = "v1";
                kind = "Service";
                metadata = {
                  name = "transmission";
                  namespace = "media";
                };
                spec = {
                  type = "ClusterIP";
                  selector = {
                    app = "transmission";
                  };
                  ports = [
                    {
                      name = "http";
                      port = 80;
                      targetPort = 9091;
                      protocol = "TCP";
                    }
                  ];
                };
              }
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
