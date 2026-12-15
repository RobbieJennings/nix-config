{
  flake.modules.nixos.prowlarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.prowlarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Prowlarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 9696;
          description = "MetalLB port for Prowlarr";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "prowlarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Prowlarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.prowlarr.enable) {
        traefikHelmValues = {
          ports.prowlarr-http = {
            port = 9200;
            exposedPort = 80;
            expose = {
              default = false;
              prowlarr = true;
            };
          };
          service.additionalServices.prowlarr.spec.type = "ClusterIP";
        };
        manifests.prowlarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "prowlarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.prowlarr.loadBalancerIP;
              selector = {
                app = "prowlarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.prowlarr.loadBalancerPort;
                  targetPort = 9696;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "prowlarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "prowlarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 9696;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "prowlarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "prowlarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.prowlarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "prowlarr";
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
              name = "prowlarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-prowlarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
