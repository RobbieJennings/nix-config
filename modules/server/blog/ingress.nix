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
          ports.blog-http = {
            port = 9081;
            exposedPort = 80;
            expose = {
              default = false;
              blog = true;
            };
          };
          service.additionalServices.blog.spec.type = "ClusterIP";
        };
        manifests.blog.content = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "blog";
              namespace = "website";
            };
            spec = {
              entryPoints = [ "blog-http" ];
              routes = [
                {
                  match = "Host(`${config.blog.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "blog";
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
              name = "blog";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-blog";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
