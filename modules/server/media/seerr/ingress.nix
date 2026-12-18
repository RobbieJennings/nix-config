{
  flake.modules.nixos.seerr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.seerr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "seerr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Seerr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.seerr.enable) {
        traefikHelmValues = {
          ports.seerr-http = {
            port = 9202;
            exposedPort = 80;
            expose = {
              default = false;
              seerr = true;
            };
          };
          service.additionalServices.seerr.spec.type = "ClusterIP";
        };
        manifests.seerr.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "seerr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "seerr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.seerr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "seerr";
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
              name = "seerr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-seerr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
