{
  flake.modules.nixos.nextcloud-ingress =
    {
      config,
      lib,
      ...
    }:
    {
      options.nextcloud = {
        host = lib.mkOption {
          type = lib.types.str;
          default = "nextcloud.${config.netbird-operator.dnsZone}";
          description = "Hostname for Nextcloud";
        };
        collaboraHost = lib.mkOption {
          type = lib.types.str;
          default = "collabora.${config.netbird-operator.dnsZone}";
          description = "Hostname for Collabora";
        };
      };

      config.services.k3s = lib.mkIf config.nextcloud.enable {
        traefikHelmValues = {
          ports = {
            nextcloud-http = {
              port = 9090;
              exposedPort = 80;
              expose = {
                default = false;
                nextcloud = true;
              };
            };
            nextcloud-collabora-http = {
              port = 9091;
              exposedPort = 80;
              expose = {
                default = false;
                nextcloud-collabora = true;
              };
            };
          };
          service.additionalServices = {
            nextcloud.spec.type = "ClusterIP";
            nextcloud-collabora.spec.type = "ClusterIP";
          };
        };
        autoDeployCharts.nextcloud.extraDeploy = [
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "nextcloud";
              namespace = "nextcloud";
            };
            spec = {
              entryPoints = [ "nextcloud-http" ];
              routes = [
                {
                  match = "Host(`${config.nextcloud.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "nextcloud";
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
            kind = "IngressRoute";
            metadata = {
              name = "nextcloud-collabora";
              namespace = "nextcloud";
            };
            spec = {
              entryPoints = [ "nextcloud-collabora-http" ];
              routes = [
                {
                  match = "Host(`${config.nextcloud.collaboraHost}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "nextcloud-collabora";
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
              name = "nextcloud";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-nextcloud";
              groups = [ { name = "All"; } ];
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "nextcloud-collabora";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-nextcloud-collabora";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
