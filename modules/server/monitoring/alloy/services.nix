{
  flake.modules.nixos.alloy-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.alloy = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.210";
          description = "MetalLB IP address for Alloy";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 12345;
          description = "MetalLB port for Alloy";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "alloy.${config.netbird-operator.dnsZone}";
          description = "Hostname for Alloy";
        };
      };

      config.services.k3s = lib.mkIf config.monitoring.alloy.enable {
        traefikHelmValues = {
          ports.alloy-http = {
            port = 9092;
            exposedPort = 80;
            expose = {
              default = false;
              alloy = true;
            };
          };
          service.additionalServices.alloy.spec.type = "ClusterIP";
        };
        autoDeployCharts.alloy.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "alloy-lb";
              namespace = "monitoring";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "monitoring";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.monitoring.alloy.loadBalancerIP;
              selector = {
                "app.kubernetes.io/name" = "alloy";
                "app.kubernetes.io/instance" = "alloy";
              };
              ports = [
                {
                  name = "http";
                  port = config.monitoring.alloy.loadBalancerPort;
                  targetPort = 12345;
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "alloy";
              namespace = "monitoring";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/name" = "alloy";
                "app.kubernetes.io/instance" = "alloy";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 12345;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "alloy";
              namespace = "monitoring";
            };
            spec = {
              entryPoints = [ "alloy-http" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.alloy.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "alloy";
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
              name = "alloy";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-alloy";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
