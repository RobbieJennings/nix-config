{
  flake.modules.nixos.lidarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.lidarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "lidarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Lidarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.lidarr.enable) {
        traefikHelmValues = {
          ports.lidarr-http = {
            port = 9099;
            exposedPort = 80;
            expose = {
              default = false;
              lidarr = true;
            };
          };
          service.additionalServices.lidarr.spec.type = "ClusterIP";
        };
        manifests.lidarr.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "lidarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "lidarr-http" ];
              routes = [
                {
                  match = "Host(`${config.media-server.lidarr.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "lidarr";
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
              name = "lidarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-lidarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
