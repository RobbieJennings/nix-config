{
  flake.modules.nixos.calibre-web-automated-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.calibre-web-automated = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "calibre-web-automated.${config.netbird-operator.dnsZone}";
          description = "Hostname for Calibre-Web-Automated";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.calibre-web-automated.enable)
          {
            traefikHelmValues = {
              ports.calibre-web-automated-https = {
                port = 9097;
                exposedPort = 443;
                expose = {
                  default = false;
                  calibre-web-automated = true;
                };
              };
              service.additionalServices.calibre-web-automated.spec.type = "ClusterIP";
            };
            manifests.calibre-web-automated.content = [
              {
                apiVersion = "cert-manager.io/v1";
                kind = "Certificate";
                metadata = {
                  name = "calibre-web-automated-tls";
                  namespace = "media";
                };
                spec = {
                  secretName = "calibre-web-automated-tls";
                  issuerRef = {
                    name = "letsencrypt-cloudflare";
                    kind = "ClusterIssuer";
                    group = "cert-manager.io";
                  };
                  dnsNames = [ config.media-server.calibre-web-automated.host ];
                };
              }
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "calibre-web-automated";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "calibre-web-automated-https" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.calibre-web-automated.host}`)";
                      kind = "Rule";
                      middlewares = [ ];
                      services = [
                        {
                          name = "calibre-web-automated";
                          port = 80;
                        }
                      ];
                    }
                  ];
                  tls.secretName = "calibre-web-automated-tls";
                };
              }
              {
                apiVersion = "netbird.io/v1alpha1";
                kind = "NetworkResource";
                metadata = {
                  name = "calibre-web-automated";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-calibre-web-automated";
                  groups = [ { name = "Homelab"; } ];
                };
              }
            ];
          };
    };
}
