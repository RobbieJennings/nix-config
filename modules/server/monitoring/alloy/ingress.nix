{
  flake.modules.nixos.alloy-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.monitoring.alloy = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "alloy.${config.netbird-operator.dnsZone}";
          description = "Hostname for Alloy";
        };
      };

      config.services.k3s = lib.mkIf config.monitoring.alloy.enable {
        traefikHelmValues = {
          ports.alloy-https = {
            port = 9092;
            exposedPort = 443;
            expose = {
              default = false;
              alloy = true;
            };
          };
          service.additionalServices.alloy.spec.type = "ClusterIP";
        };
        autoDeployCharts.alloy.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "alloy-tls";
              namespace = "monitoring";
            };
            spec = {
              secretName = "alloy-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.monitoring.alloy.host ];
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
              entryPoints = [ "alloy-https" ];
              routes = [
                {
                  match = "Host(`${config.monitoring.alloy.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "alloy";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "alloy-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
