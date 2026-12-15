{
  flake.modules.nixos.grafana-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.grafana = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.210";
          description = "MetalLB IP address for Grafana";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 3000;
          description = "MetalLB port for Grafana";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "grafana.${config.netbird-operator.dnsZone}";
          description = "Hostname for Grafana";
        };
      };

      config.services.k3s = lib.mkIf config.monitoring.grafana.enable {
        traefikHelmValues = {
          ports.grafana-http = {
            port = 9093;
            exposedPort = 80;
            expose = {
              default = false;
              grafana = true;
            };
          };
          service.additionalServices.grafana.spec.type = "ClusterIP";
        };
        autoDeployCharts.grafana.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "grafana-lb";
              namespace = "monitoring";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "monitoring";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.monitoring.grafana.loadBalancerIP;
              selector = {
                "app.kubernetes.io/name" = "grafana";
                "app.kubernetes.io/instance" = "grafana";
              };
              ports = [
                {
                  name = "http";
                  port = config.monitoring.grafana.loadBalancerPort;
                  targetPort = 3000;
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "grafana";
              namespace = "monitoring";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/name" = "grafana";
                "app.kubernetes.io/instance" = "grafana";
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
              name = "grafana";
              namespace = "monitoring";
            };
            spec = {
              entryPoints = [ "grafana-http" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.grafana.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "grafana";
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
              name = "grafana";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-grafana";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
