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
          ports.prometheus-https = {
            port = 9094;
            exposedPort = 443;
            expose = {
              default = false;
              prometheus = true;
            };
          };
          service.additionalServices.prometheus.spec.type = "ClusterIP";
        };
        autoDeployCharts.prometheus.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "prometheus-tls";
              namespace = "monitoring";
            };
            spec = {
              secretName = "prometheus-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.monitoring.prometheus.host ];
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
              entryPoints = [ "prometheus-https" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.prometheus.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "prometheus";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "prometheus-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
