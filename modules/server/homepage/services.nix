{
  flake.modules.nixos.homepage-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.homepage = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.200";
          description = "MetalLB IP address for Homepage";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 80;
          description = "MetalLB port for Homepage";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "homepage.${config.netbird-operator.dnsZone}";
          description = "Hostname for Homepage";
        };
      };

      config.services.k3s = lib.mkIf config.homepage.enable {
        traefikHelmValues = {
          ports.homepage-http = {
            port = 9080;
            exposedPort = 80;
            expose = {
              default = false;
              homepage = true;
            };
          };
          service.additionalServices.homepage.spec.type = "ClusterIP";
        };
        manifests.homepage.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "homepage-lb";
              namespace = "homepage";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.homepage.loadBalancerIP;
              selector = {
                app = "homepage";
              };
              ports = [
                {
                  name = "http";
                  port = config.homepage.loadBalancerPort;
                  targetPort = 3000;
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "homepage";
              namespace = "homepage";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "homepage";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 3000;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "homepage";
              namespace = "homepage";
            };
            spec = {
              entryPoints = [ "homepage-http" ];
              routes = [
                {
                  match = "Host(`${config.homepage.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "homepage";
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
              name = "homepage";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-homepage";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
