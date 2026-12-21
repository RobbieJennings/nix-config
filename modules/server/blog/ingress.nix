{
  flake.modules.nixos.blog-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.blog = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "blog.${config.netbird-operator.dnsZone}";
          description = "Hostname for Blog";
        };
      };

      config.services.k3s = lib.mkIf config.blog.enable {
        traefikHelmValues = {
          ports.blog-https = {
            port = 9081;
            exposedPort = 443;
            expose = {
              default = false;
              blog = true;
            };
          };
          service.additionalServices.blog.spec.type = "ClusterIP";
        };
        manifests.blog.content = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "blog-tls";
              namespace = "website";
            };
            spec = {
              secretName = "blog-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.blog.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "blog";
              namespace = "website";
            };
            spec = {
              entryPoints = [ "blog-https" ];
              routes = [
                {
                  match = "Host(`${config.blog.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "blog";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "blog-tls";
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "blog";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-blog";
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
