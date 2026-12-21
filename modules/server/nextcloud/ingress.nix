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
            nextcloud-https = {
              port = 9090;
              exposedPort = 443;
              expose = {
                default = false;
                nextcloud = true;
              };
            };
            nextcloud-collabora-https = {
              port = 9091;
              exposedPort = 443;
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
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "nextcloud-tls";
              namespace = "nextcloud";
            };
            spec = {
              secretName = "nextcloud-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.nextcloud.host ];
            };
          }
          {
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "nextcloud-collabora-tls";
              namespace = "nextcloud";
            };
            spec = {
              secretName = "nextcloud-collabora-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.nextcloud.collaboraHost ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "nextcloud";
              namespace = "nextcloud";
            };
            spec = {
              entryPoints = [ "nextcloud-https" ];
              routes = [
                {
                  match = "Host(`${config.nextcloud.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "nextcloud";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "nextcloud-tls";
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
              entryPoints = [ "nextcloud-collabora-https" ];
              routes = [
                {
                  match = "Host(`${config.nextcloud.collaboraHost}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "nextcloud-collabora";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "nextcloud-collabora-tls";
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
              groups = [ { name = "Homelab"; } ];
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
