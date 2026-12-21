{
  flake.modules.nixos.prowlarr-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.prowlarr = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "prowlarr.${config.netbird-operator.dnsZone}";
          description = "Hostname for Prowlarr";
        };
      };

      config.services.k3s = lib.mkIf (config.media-server.enable && config.media-server.prowlarr.enable) {
        traefikHelmValues = {
          ports.prowlarr-https = {
            port = 9200;
            exposedPort = 443;
            expose = {
              default = false;
              prowlarr = true;
            };
          };
          service.additionalServices.prowlarr.spec.type = "ClusterIP";
        };
        manifests.prowlarr.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "prowlarr-tls";
              namespace = "media";
            };
            spec = {
              secretName = "prowlarr-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.media-server.prowlarr.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "prowlarr";
              namespace = "media";
            };
            spec = {
              entryPoints = [ "prowlarr-https" ];
              routes = [
                {
                  match = "Host(`${config.media-server.prowlarr.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "prowlarr";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "prowlarr-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "prowlarr";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-prowlarr";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
