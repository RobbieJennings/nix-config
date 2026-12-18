{
  flake.modules.nixos.bazarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.bazarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "bazarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Bazarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
        traefikHelmValues = {
          ports.bazarr-http = {
            port = 9096;
            exposedPort = 80;
            expose = {
              default = false;
              bazarr = true;
            };
          };
          service.additionalServices.bazarr.spec.type = "ClusterIP";
        };
        manifests.bazarr.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "bazarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.bazarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "bazarr";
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
              name = "bazarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-bazarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
