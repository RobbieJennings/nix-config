{
  flake.modules.nixos.sonarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.sonarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "sonarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Sonarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.sonarr.enable) {
        traefikHelmValues = {
          ports.sonarr-http = {
            port = 9204;
            exposedPort = 80;
            expose = {
              default = false;
              sonarr = true;
            };
          };
          service.additionalServices.sonarr.spec.type = "ClusterIP";
        };
        manifests.sonarr.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "sonarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "sonarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.sonarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "sonarr";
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
              name = "sonarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-sonarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
