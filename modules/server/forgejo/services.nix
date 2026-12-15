{
  flake.modules.nixos.forgejo-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.forgejo = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.204";
          description = "MetalLB IP address for Forgejo";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 3000;
          description = "MetalLB port for Forgejo";
        };
        loadBalancerSshPort = lib.mkOption {
          type = lib.types.int;
          default = 22;
          description = "MetalLB ssh port for Forgejo";
        };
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
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "forgejo-lb";
              namespace = "forgejo";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              inherit (config.forgejo) loadBalancerIP;
              selector = {
                "app.kubernetes.io/name" = "forgejo";
                "app.kubernetes.io/instance" = "forgejo";
                "app" = "forgejo";
              };
              ports = [
                {
                  name = "http";
                  port = config.forgejo.loadBalancerPort;
                  targetPort = 3000;
                  protocol = "TCP";
                }
                {
                  name = "ssh";
                  port = config.forgejo.loadBalancerSshPort;
                  targetPort = 2222;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "forgejo";
              namespace = "forgejo";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/name" = "forgejo";
                "app.kubernetes.io/instance" = "forgejo";
                "app" = "forgejo";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 3000;
                  protocol = "TCP";
                }
                {
                  name = "ssh";
                  port = 22;
                  targetPort = 2222;
                  protocol = "TCP";
                }
              ];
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
