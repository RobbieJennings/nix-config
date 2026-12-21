{
  flake.modules.nixos.shelfmark-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.shelfmark = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "shelfmark.${config.netbird-operator.dnsZone}";
          description = "Hostname for Shelfmark";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.shelfmark.enable)
          {
            traefikHelmValues = {
              ports.shelfmark-https = {
                port = 9203;
                exposedPort = 443;
                expose = {
                  default = false;
                  shelfmark = true;
                };
              };
              service.additionalServices.shelfmark.spec.type = "ClusterIP";
            };
            manifests.shelfmark.content = [
              {
                apiVersion = "cert-manager.io/v1";
                kind = "Certificate";
                metadata = {
                  name = "shelfmark-tls";
                  namespace = "media";
                };
                spec = {
                  secretName = "shelfmark-tls";
                  issuerRef = {
                    name = "letsencrypt-cloudflare";
                    kind = "ClusterIssuer";
                    group = "cert-manager.io";
                  };
                  dnsNames = [ config.media-server.shelfmark.host ];
                };
              }
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "shelfmark";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "shelfmark-https" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.shelfmark.host}`)";
                      kind = "Rule";
                      middlewares = [ ];
                      services = [
                        {
                          name = "shelfmark";
                          port = 80;
                        }
                      ];
                    }
                  ];
                  tls.secretName = "shelfmark-tls";
                };
              }
              {
                apiVersion = "netbird.io/v1alpha1";
                kind = "NetworkResource";
                metadata = {
                  name = "shelfmark";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-shelfmark";
                  groups = [ { name = "Homelab"; } ];
                };
              }
            ];
          };
    };
}
