{
  flake.modules.nixos.vaultwarden-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.vaultwarden = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "vaultwarden.${config.netbird-operator.dnsZone}";
          description = "Hostname for Vaultwarden";
        };
      };

      config.services.k3s = lib.mkIf config.vaultwarden.enable {
        traefikHelmValues = {
          ports.vaultwarden-https = {
            port = 9208;
            exposedPort = 443;
            expose = {
              default = false;
              vaultwarden = true;
            };
          };
          service.additionalServices.vaultwarden.spec.type = "ClusterIP";
        };
        manifests.vaultwarden.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "vaultwarden-tls";
              namespace = "vaultwarden";
            };
            spec = {
              secretName = "vaultwarden-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.vaultwarden.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "vaultwarden";
              namespace = "vaultwarden";
            };
            spec = {
              entryPoints = [ "vaultwarden-https" ];
              routes = [
                {
                  match = "Host(`${config.vaultwarden.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "vaultwarden";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "vaultwarden-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "vaultwarden";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-vaultwarden";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
