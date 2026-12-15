{
  flake.modules.nixos.radarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.radarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Radarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 7878;
          description = "MetalLB port for Radarr";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "radarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Radarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.radarr.enable) {
        traefikHelmValues = {
          ports.radarr-http = {
            port = 9201;
            exposedPort = 80;
            expose = {
              default = false;
              radarr = true;
            };
          };
          service.additionalServices.radarr.spec.type = "ClusterIP";
        };
        manifests.radarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "radarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.radarr.loadBalancerIP;
              selector = {
                app = "radarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.radarr.loadBalancerPort;
                  targetPort = 7878;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "radarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "radarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 7878;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "radarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "radarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.radarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "radarr";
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
              name = "radarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-radarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
