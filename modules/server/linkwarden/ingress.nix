{
  flake.modules.nixos.linkwarden-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "linkwarden.${config.netbird-operator.dnsZone}";
          description = "Hostname for Linkwarden";
        };
      };

      config.services.k3s = lib.mkIf config.linkwarden.enable {
        traefikHelmValues = {
          ports.linkwarden-https = {
            port = 9209;
            exposedPort = 443;
            expose = {
              default = false;
              linkwarden = true;
            };
          };
          service.additionalServices.linkwarden.spec.type = "ClusterIP";
        };
        manifests.linkwarden.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "linkwarden-tls";
              namespace = "linkwarden";
            };
            spec = {
              secretName = "linkwarden-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.linkwarden.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "linkwarden";
              namespace = "linkwarden";
            };
            spec = {
              entryPoints = [ "linkwarden-https" ];
              routes = [
                {
                  match = "Host(`${config.linkwarden.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "linkwarden";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "linkwarden-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "linkwarden";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-linkwarden";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
