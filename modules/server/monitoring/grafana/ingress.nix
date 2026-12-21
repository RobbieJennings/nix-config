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
          ports.grafana-https = {
            port = 9093;
            exposedPort = 443;
            expose = {
              default = false;
              grafana = true;
            };
          };
          service.additionalServices.grafana.spec.type = "ClusterIP";
        };
        autoDeployCharts.grafana.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "grafana-tls";
              namespace = "monitoring";
            };
            spec = {
              secretName = "grafana-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.monitoring.grafana.host ];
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
              entryPoints = [ "grafana-https" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.grafana.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "grafana";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "grafana-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
