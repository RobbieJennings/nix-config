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
          ports.bazarr-https = {
            port = 9096;
            exposedPort = 443;
            expose = {
              default = false;
              bazarr = true;
            };
          };
          service.additionalServices.bazarr.spec.type = "ClusterIP";
        };
        manifests.bazarr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "bazarr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "bazarr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.bazarr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "bazarr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.bazarr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "bazarr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "bazarr-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
