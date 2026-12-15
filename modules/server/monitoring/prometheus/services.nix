{
  flake.modules.nixos.prometheus-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.prometheus = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.210";
          description = "MetalLB IP address for Prometheus";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 9090;
          description = "MetalLB port for Prometheus";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "prometheus.${config.netbird-operator.dnsZone}";
          description = "Hostname for Prometheus";
        };
      };

      config.services.k3s = lib.mkIf config.monitoring.prometheus.enable {
        traefikHelmValues = {
          ports.prometheus-http = {
            port = 9094;
            exposedPort = 80;
            expose = {
              default = false;
              prometheus = true;
            };
          };
          service.additionalServices.prometheus.spec.type = "ClusterIP";
        };
        autoDeployCharts.prometheus.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "prometheus-lb";
              namespace = "monitoring";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "monitoring";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.monitoring.prometheus.loadBalancerIP;
              selector = {
                "app.kubernetes.io/name" = "prometheus";
                "app.kubernetes.io/instance" = "prometheus-kube-prometheus-prometheus";
              };
              ports = [
                {
                  name = "http";
                  port = config.monitoring.prometheus.loadBalancerPort;
                  targetPort = 9090;
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "prometheus";
              namespace = "monitoring";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/name" = "prometheus";
                "app.kubernetes.io/instance" = "prometheus-kube-prometheus-prometheus";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 9090;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "prometheus";
              namespace = "monitoring";
            };
            spec = {
              entryPoints = [ "prometheus-http" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.prometheus.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "prometheus";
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
              name = "prometheus";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-prometheus";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
