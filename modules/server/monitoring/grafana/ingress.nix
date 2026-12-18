{
  flake.modules.nixos.grafana-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.grafana = {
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
