{
  flake.modules.nixos.bazarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.bazarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Bazarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 6767;
          description = "MetalLB port for Bazarr";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "bazarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Bazarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
        traefikHelmValues = {
          ports.bazarr-http = {
            port = 9096;
            exposedPort = 80;
            expose = {
              default = false;
              bazarr = true;
            };
          };
          service.additionalServices.bazarr.spec.type = "ClusterIP";
        };
        manifests.bazarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "bazarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.bazarr.loadBalancerIP;
              selector = {
                app = "bazarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.bazarr.loadBalancerPort;
                  targetPort = 6767;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "bazarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 6767;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "bazarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.bazarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "bazarr";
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
              name = "bazarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-bazarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
