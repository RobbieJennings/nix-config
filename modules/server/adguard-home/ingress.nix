{
  flake.modules.nixos.adguard-home-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.adguard-home = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "adguard-home.${config.netbird-operator.dnsZone}";
          description = "Hostname for AdGuard Home";
        };
      };

      config.services.k3s = lib.mkIf config.adguard-home.enable {
        traefikHelmValues = {
          ports = {
            adguard-https = {
              port = 9206;
              exposedPort = 443;
              expose = {
                default = false;
                adguard-home = true;
              };
            };
            adguard-setup = {
              port = 9207;
              exposedPort = 3000;
              expose = {
                default = false;
                adguard-home = true;
              };
            };
          };
          service.additionalServices.adguard-home.spec.type = "ClusterIP";
        };
        manifests.adguard-home.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "adguard-home-tls";
              namespace = "adguard-home";
            };
            spec = {
              secretName = "adguard-home-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.adguard-home.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "adguard-home";
              namespace = "adguard-home";
            };
            spec = {
              entryPoints = [ "adguard-https" ];
              routes = [
                {
                  match = "Host(`${config.adguard-home.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "adguard-home";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "adguard-home-tls";
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "adguard-home-web-setup";
              namespace = "adguard-home";
            };
            spec = {
              entryPoints = [ "adguard-setup" ];
              routes = [
                {
                  match = "Host(`${config.adguard-home.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "adguard-home";
                      port = 3000;
                    }
                  ];
                }
              ];
              tls.secretName = "adguard-home-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "adguard-home";
              namespace = "adguard-home";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "adguard-home-dns";
              groups = [ { name = "Homelab"; } ];
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "adguard-home";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-adguard-home";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
