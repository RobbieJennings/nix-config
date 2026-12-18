{
  flake.modules.nixos.forgejo-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.forgejo = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "forgejo.${config.netbird-operator.dnsZone}";
          description = "Hostname for Forgejo";
        };
      };

      config.services.k3s = lib.mkIf config.forgejo.enable {
        traefikHelmValues = {
          ports = {
            forgejo-http = {
              port = 9082;
              exposedPort = 80;
              expose = {
                default = false;
                forgejo = true;
              };
            };
            forgejo-ssh = {
              port = 9083;
              exposedPort = 22;
              expose = {
                default = false;
                forgejo = true;
              };
            };
          };
          service.additionalServices.forgejo.spec.type = "ClusterIP";
        };
        autoDeployCharts.forgejo.extraDeploy = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "forgejo";
              namespace = "forgejo";
            };
            spec = {
              entryPoints = [ "forgejo-http" ];
              routes = [
                {
                  match = "Host(`${config.forgejo.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "forgejo";
                      port = 80;
                    }
                  ];
                }
              ];
              # tls.secretName = "your-secret-name";
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRouteTCP";
            metadata = {
              name = "forgejo-ssh";
              namespace = "forgejo";
            };
            spec = {
              entryPoints = [ "forgejo-ssh" ];
              routes = [
                {
                  match = "HostSNI(`*`)";
                  services = [
                    {
                      name = "forgejo";
                      port = 22;
                    }
                  ];
                }
              ];
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "forgejo";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-forgejo";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
