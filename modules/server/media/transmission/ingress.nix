{
  flake.modules.nixos.transmission-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.transmission = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "transmission.${config.netbird-operator.dnsZone}";
          description = "Hostname for Transmission";
        };
      };

      config.services.k3s =
        lib.mkIf (config.media-server.enable && config.media-server.transmission.enable)
          {
            traefikHelmValues = {
              ports.transmission-https = {
                port = 9205;
                exposedPort = 443;
                expose = {
                  default = false;
                  transmission = true;
                };
              };
              service.additionalServices.transmission.spec.type = "ClusterIP";
            };
            manifests.transmission.content = [
              {
                apiVersion = "cert-manager.io/v1";
                kind = "Certificate";
                metadata = {
                  name = "transmission-tls";
                  namespace = "media";
                };
                spec = {
                  secretName = "transmission-tls";
                  issuerRef = {
                    name = "letsencrypt-cloudflare";
                    kind = "ClusterIssuer";
                    group = "cert-manager.io";
                  };
                  dnsNames = [ config.media-server.transmission.host ];
                };
              }
              {
                apiVersion = "traefik.io/v1alpha1";
                kind = "IngressRoute";
                metadata = {
                  name = "transmission";
                  namespace = "media";
                };
                spec = {
                  entryPoints = [ "transmission-https" ];
                  routes = [
                    {
                      match = "Host(`${config.media-server.transmission.host}`)";
                      kind = "Rule";
                      middlewares = [ ];
                      services = [
                        {
                          name = "transmission";
                          port = 80;
                        }
                      ];
                    }
                  ];
                  tls.secretName = "transmission-tls";
                };
              }
              {
                apiVersion = "netbird.io/v1alpha1";
                kind = "NetworkResource";
                metadata = {
                  name = "transmission";
                  namespace = "kube-system";
                };
                spec = {
                  networkRouterRef = {
                    name = "homelab";
                    namespace = "netbird";
                  };
                  serviceRef.name = "traefik-transmission";
                  groups = [ { name = "Homelab"; } ];
                };
              }
            ];
          };
    };
}
