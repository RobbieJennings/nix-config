{
  flake.modules.nixos.lidarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.lidarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Lidarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8686;
          description = "MetalLB port for Lidarr";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "lidarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Lidarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.lidarr.enable) {
        traefikHelmValues = {
          ports.lidarr-http = {
            port = 9099;
            exposedPort = 80;
            expose = {
              default = false;
              lidarr = true;
            };
          };
          service.additionalServices.lidarr.spec.type = "ClusterIP";
        };
        manifests.lidarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "lidarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.lidarr.loadBalancerIP;
              selector = {
                app = "lidarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.lidarr.loadBalancerPort;
                  targetPort = 8686;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "lidarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "lidarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 8686;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "lidarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "lidarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.lidarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "lidarr";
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
              name = "lidarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-lidarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
