{
  flake.modules.nixos.jellyfin-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.jellyfin = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "jellyfin.${config.netbird-operator.dnsZone}";
          description = "Hostname for Jellyfin";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.jellyfin.enable) {
        traefikHelmValues = {
          ports.jellyfin-https = {
            port = 9098;
            exposedPort = 443;
            expose = {
              default = false;
              jellyfin = true;
            };
          };
          service.additionalServices.jellyfin.spec.type = "ClusterIP";
        };
        manifests.jellyfin.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "jellyfin-tls";
              namespace = "media";
            };
            spec = {
              secretName = "jellyfin-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.jellyfin.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "jellyfin";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "jellyfin-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.jellyfin.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "jellyfin";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "jellyfin-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "jellyfin";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-jellyfin";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
