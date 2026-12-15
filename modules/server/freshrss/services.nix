{
  flake.modules.nixos.freshrss-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.freshrss = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.207";
          description = "MetalLB IP address for FreshRSS";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 80;
          description = "MetalLB port for FreshRSS";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "freshrss.${config.netbird-operator.dnsZone}";
          description = "Hostname for FreshRSS";
        };
      };

      config.services.k3s = lib.mkIf config.freshrss.enable {
        traefikHelmValues = {
          ports.freshrss-http = {
            port = 9084;
            exposedPort = 80;
            expose = {
              default = false;
              freshrss = true;
            };
          };
          service.additionalServices.freshrss.spec.type = "ClusterIP";
        };
        manifests.freshrss.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "freshrss-lb";
              namespace = "freshrss";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.freshrss.loadBalancerIP;
              selector = {
                app = "freshrss";
              };
              ports = [
                {
                  name = "http";
                  port = config.freshrss.loadBalancerPort;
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
              name = "freshrss";
              namespace = "freshrss";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "freshrss";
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
              name = "freshrss";
              namespace = "freshrss";
            };
            spec = {
              entryPoints = [ "freshrss-http" ];
              routes = [
                {
                  match = "Host(`${config.freshrss.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "freshrss";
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
              name = "freshrss";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-freshrss";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
