{
  flake.modules.nixos.longhorn-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.longhorn = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "longhorn.${config.netbird-operator.dnsZone}";
          description = "Hostname for Longhorn";
        };
      };

      config.services.k3s = lib.mkIf config.longhorn.enable {
        traefikHelmValues = {
          ports.longhorn-https = {
            port = 9089;
            exposedPort = 443;
            expose = {
              default = false;
              longhorn = true;
            };
          };
          service.additionalServices.longhorn.spec.type = "ClusterIP";
        };
        autoDeployCharts.longhorn.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "longhorn-tls";
              namespace = "longhorn-system";
            };
            spec = {
              secretName = "longhorn-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.longhorn.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "longhorn";
              namespace = "longhorn-system";
            };
            spec = {
              entryPoints = [ "longhorn-https" ];
              routes = [
                {
                  match = "Host(`${config.longhorn.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "longhorn";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "longhorn-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "longhorn";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-longhorn";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
