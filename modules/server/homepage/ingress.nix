{
  flake.modules.nixos.homepage-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.homepage = {
        host = lib.mkOption {
          type = lib.types.str;
          default = config.netbird-operator.dnsZone;
          description = "Hostname for Homepage";
        };
      };

      config.services.k3s = lib.mkIf config.homepage.enable {
        traefikHelmValues = {
          ports.homepage-https = {
            port = 9080;
            exposedPort = 443;
            expose = {
              default = false;
              homepage = true;
            };
          };
          service.additionalServices.homepage.spec.type = "ClusterIP";
        };
        manifests.homepage.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "homepage-tls";
              namespace = "homepage";
            };
            spec = {
              secretName = "homepage-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.homepage.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "homepage";
              namespace = "homepage";
            };
            spec = {
              entryPoints = [ "homepage-https" ];
              routes = [
                {
                  match = "Host(`${config.homepage.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "homepage";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "homepage-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "homepage";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-homepage";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
