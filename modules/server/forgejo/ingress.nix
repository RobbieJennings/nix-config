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
            forgejo-https = {
              port = 9082;
              exposedPort = 443;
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
            apiVersion = "cert-manager.io/v1";
            kind = "Certificate";
            metadata = {
              name = "forgejo-tls";
              namespace = "forgejo";
            };
            spec = {
              secretName = "forgejo-tls";
              issuerRef = {
                name = "letsencrypt-cloudflare";
                kind = "ClusterIssuer";
                group = "cert-manager.io";
              };
              dnsNames = [ config.forgejo.host ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "forgejo";
              namespace = "forgejo";
            };
            spec = {
              entryPoints = [ "forgejo-https" ];
              routes = [
                {
                  match = "Host(`${config.forgejo.host}`)";
                  kind = "Rule";
                  middlewares = [ ];
                  services = [
                    {
                      name = "forgejo";
                      port = 80;
                    }
                  ];
                }
              ];
              tls.secretName = "forgejo-tls";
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
              groups = [ { name = "Homelab"; } ];
            };
          }
        ];
      };
    };
}
