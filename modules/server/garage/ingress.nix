{
  flake.modules.nixos.garage-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.garage = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "garage.${config.netbird-operator.dnsZone}";
          description = "Hostname for Garage S3 API";
        };
      };

      config.services.k3s = lib.mkIf config.garage.enable {
        traefikHelmValues = {
          ports = {
            garage-api = {
              port = 9085;
              exposedPort = 3900;
              expose = {
                default = false;
                garage = true;
              };
            };
            garage-web = {
              port = 9086;
              exposedPort = 3902;
              expose = {
                default = false;
                garage = true;
              };
            };
            garage-admin = {
              port = 9087;
              exposedPort = 3903;
              expose = {
                default = false;
                garage = true;
              };
            };
          };
          service.additionalServices.garage.spec.type = "ClusterIP";
        };
        autoDeployCharts.garage.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "garage-tls";
              namespace = "garage";
            };
            spec = {
              secretName = "garage-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.garage.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-api";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-api" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "garage";
                      port = 3900;
                    }
                  ];
                }
              ];
              tls.secretName = "garage-tls";
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-web";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-web" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "garage";
                      port = 3902;
                    }
                  ];
                }
              ];
              tls.secretName = "garage-tls";
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-admin";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-admin" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "garage-admin";
                      port = 3903;
                    }
                  ];
                }
              ];
              tls.secretName = "garage-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "garage";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-garage";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
