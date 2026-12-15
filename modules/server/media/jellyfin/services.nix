{
  flake.modules.nixos.jellyfin-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.jellyfin = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Jellyfin";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8096;
          description = "MetalLB port for Jellyfin";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "jellyfin.${config.netbird-operator.dnsZone}";
          description = "Hostname for Jellyfin";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.jellyfin.enable) {
        traefikHelmValues = {
          ports.jellyfin-http = {
            port = 9098;
            exposedPort = 80;
            expose = {
              default = false;
              jellyfin = true;
            };
          };
          service.additionalServices.jellyfin.spec.type = "ClusterIP";
        };
        manifests.jellyfin.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "jellyfin-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.jellyfin.loadBalancerIP;
              selector = {
                app = "jellyfin";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.jellyfin.loadBalancerPort;
                  targetPort = 8096;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "jellyfin";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "jellyfin";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 8096;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "jellyfin";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "jellyfin-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.jellyfin.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "jellyfin";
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
              name = "jellyfin";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-jellyfin";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
