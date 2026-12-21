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
          ports.lidarr-https = {
            port = 9099;
            exposedPort = 443;
            expose = {
              default = false;
              lidarr = true;
            };
          };
          service.additionalServices.lidarr.spec.type = "ClusterIP";
        };
        manifests.lidarr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "lidarr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "lidarr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.lidarr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "lidarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "lidarr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.lidarr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "lidarr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "lidarr-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
