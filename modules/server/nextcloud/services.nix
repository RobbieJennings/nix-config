{
  flake.modules.nixos.nextcloud-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.nextcloud = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.203";
          description = "MetalLB IP address for Nextcloud";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 8080;
          description = "MetalLB port for Nextcloud";
        };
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
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "nextcloud-lb";
              namespace = "nextcloud";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "nextcloud";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.nextcloud.loadBalancerIP;
              selector = {
                "app.kubernetes.io/component" = "app";
                "app.kubernetes.io/instance" = "nextcloud";
                "app.kubernetes.io/name" = "nextcloud";
              };
              ports = [
                {
                  name = "http";
                  port = config.nextcloud.loadBalancerPort;
                  targetPort = 80;
                  protocol = "TCP";
                }
              ];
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
          {
            apiVersion = "v1";
            kind = "ConfigMap";
            metadata = {
              name = "coredns-custom";
              namespace = "kube-system";
            };
            data."nextcloud.override" = ''
              rewrite name exact ${config.nextcloud.host} nextcloud.nextcloud.svc.cluster.local
            '';
          }
        ];
      };
    };
}
