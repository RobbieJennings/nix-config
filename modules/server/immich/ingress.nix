{
  flake.modules.nixos.immich-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.immich = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "immich.${config.netbird-operator.dnsZone}";
          description = "Hostname for Immich";
        };
      };

      config.services.k3s = lib.mkIf config.immich.enable {
        traefikHelmValues = {
          ports.immich-https = {
            port = 9088;
            exposedPort = 443;
            expose = {
              default = false;
              immich = true;
            };
          };
          service.additionalServices.immich.spec.type = "ClusterIP";
        };
        autoDeployCharts.immich.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "immich-tls";
              namespace = "immich";
            };
            spec = {
              secretName = "immich-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.immich.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "immich";
              namespace = "immich";
            };
            spec = {
              entryPoints = [ "immich-https" ];
              routes = [
                {
                  match = "Host(`${config.immich.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "immich";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "immich-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "immich";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-immich";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
