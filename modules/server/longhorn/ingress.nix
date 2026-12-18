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
          ports.longhorn-http = {
            port = 9089;
            exposedPort = 80;
            expose = {
              default = false;
              longhorn = true;
            };
          };
          service.additionalServices.longhorn.spec.type = "ClusterIP";
        };
        autoDeployCharts.longhorn.extraDeploy = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "longhorn";
              namespace = "longhorn-system";
            };
            spec = {
              entryPoints = [ "longhorn-http" ];
              routes = [
                {
                  match = "Host(`${config.longhorn.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "longhorn";
                      port = 80;
                    }
                  ];
                }
              ];
              # tls.secretName = "your-secret-name";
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
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
