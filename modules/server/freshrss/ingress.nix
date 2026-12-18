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
          ports.freshrss-http = {
            port = 9084;
            exposedPort = 80;
            expose = {
              default = false;
              freshrss = true;
            };
          };
          service.additionalServices.freshrss.spec.type = "ClusterIP";
        };
        manifests.freshrss.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "freshrss";
              namespace = "freshrss";
            };
            spec = {
              entryPoints = [ "freshrss-http" ];
              routes = [
                {
                  match = "Host(`${config.freshrss.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "freshrss";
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
              name = "freshrss";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-freshrss";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
