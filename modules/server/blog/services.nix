{
  flake.modules.nixos.blog-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.blog = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.209";
          description = "MetalLB IP address for Blog";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8080;
          description = "MetalLB port for Blog";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "blog.${config.netbird-operator.dnsZone}";
          description = "Hostname for Blog";
        };
      };

      config.services.k3s = lib.mkIf config.blog.enable {
        traefikHelmValues = {
          ports.blog-http = {
            port = 9081;
            exposedPort = 80;
            expose = {
              default = false;
              blog = true;
            };
          };
          service.additionalServices.blog.spec.type = "ClusterIP";
        };
        manifests.blog.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "blog-lb";
              namespace = "website";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.blog.loadBalancerIP;
              selector = {
                app = "blog";
              };
              ports = [
                {
                  name = "http";
                  port = config.blog.loadBalancerPort;
                  targetPort = 8080;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "blog";
              namespace = "website";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "blog";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 8080;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "blog";
              namespace = "website";
            };
            spec = {
              entryPoints = [ "blog-http" ];
              routes = [
                {
                  match = "Host(`${config.blog.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "blog";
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
              name = "blog";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-blog";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
