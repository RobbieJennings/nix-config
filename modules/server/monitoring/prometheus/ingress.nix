{
  flake.modules.nixos.prometheus-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.prometheus = {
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
