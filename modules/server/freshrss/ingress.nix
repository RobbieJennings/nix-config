{
  flake.modules.nixos.freshrss-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.freshrss = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "freshrss.${config.netbird-operator.dnsZone}";
          description = "Hostname for FreshRSS";
        };
      };

      config.services.k3s = lib.mkIf config.freshrss.enable {
        traefikHelmValues = {
          ports.freshrss-https = {
            port = 9084;
            exposedPort = 443;
            expose = {
              default = false;
              freshrss = true;
            };
          };
          service.additionalServices.freshrss.spec.type = "ClusterIP";
        };
        manifests.freshrss.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "freshrss-tls";
              namespace = "freshrss";
            };
            spec = {
              secretName = "freshrss-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.freshrss.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "freshrss";
              namespace = "freshrss";
            };
            spec = {
              entryPoints = [ "freshrss-https" ];
              routes = [
                {
                  match = "Host(`${config.freshrss.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "freshrss";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "freshrss-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "freshrss";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-freshrss";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
