{
  flake.modules.nixos.sonarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.sonarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Sonarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8989;
          description = "MetalLB port for Sonarr";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "sonarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Sonarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.sonarr.enable) {
        traefikHelmValues = {
          ports.sonarr-http = {
            port = 9204;
            exposedPort = 80;
            expose = {
              default = false;
              sonarr = true;
            };
          };
          service.additionalServices.sonarr.spec.type = "ClusterIP";
        };
        manifests.sonarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "sonarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.sonarr.loadBalancerIP;
              selector = {
                app = "sonarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.sonarr.loadBalancerPort;
                  targetPort = 8989;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "sonarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "sonarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 8989;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "sonarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "sonarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.sonarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "sonarr";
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
              name = "sonarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-sonarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
