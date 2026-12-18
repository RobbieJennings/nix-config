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
          ports.immich-http = {
            port = 9088;
            exposedPort = 80;
            expose = {
              default = false;
              immich = true;
            };
          };
          service.additionalServices.immich.spec.type = "ClusterIP";
        };
        autoDeployCharts.immich.extraDeploy = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "immich";
              namespace = "immich";
            };
            spec = {
              entryPoints = [ "immich-http" ];
              routes = [
                {
                  match = "Host(`${config.immich.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "immich";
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
              name = "immich";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-immich";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
