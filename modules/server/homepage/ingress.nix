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
          ports.homepage-http = {
            port = 9080;
            exposedPort = 80;
            expose = {
              default = false;
              homepage = true;
            };
          };
          service.additionalServices.homepage.spec.type = "ClusterIP";
        };
        manifests.homepage.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "homepage";
              namespace = "homepage";
            };
            spec = {
              entryPoints = [ "homepage-http" ];
              routes = [
                {
                  match = "Host(`${config.homepage.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "homepage";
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
              name = "homepage";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-homepage";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
