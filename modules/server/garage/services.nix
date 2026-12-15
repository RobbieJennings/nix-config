{
  flake.modules.nixos.garage-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.garage = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.208";
          description = "MetalLB IP address for Garage";
        };
        loadBalancerApiPort = lib.mkOption {
          type = lib.types.int;
          default = 3900;
          description = "MetalLB port for Garage API";
        };
        loadBalancerWebPort = lib.mkOption {
          type = lib.types.int;
          default = 3902;
          description = "MetalLB port for Garage Web";
        };
        loadBalancerAdminPort = lib.mkOption {
          type = lib.types.int;
          default = 3903;
          description = "MetalLB port for Garage Admin";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "garage.${config.netbird-operator.dnsZone}";
          description = "Hostname for Garage S3 API";
        };
      };

      config.services.k3s = lib.mkIf config.garage.enable {
        traefikHelmValues = {
          ports = {
            garage-api = {
              port = 9085;
              exposedPort = 3900;
              expose = {
                default = false;
                garage = true;
              };
            };
            garage-web = {
              port = 9086;
              exposedPort = 3902;
              expose = {
                default = false;
                garage = true;
              };
            };
            garage-admin = {
              port = 9087;
              exposedPort = 3903;
              expose = {
                default = false;
                garage = true;
              };
            };
          };
          service.additionalServices.garage.spec.type = "ClusterIP";
        };
        autoDeployCharts.garage.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "garage-lb";
              namespace = "garage";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "garage";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.garage.loadBalancerIP;
              selector = {
                "app.kubernetes.io/instance" = "garage";
                "app.kubernetes.io/name" = "garage";
              };
              ports = [
                {
                  name = "api";
                  port = config.garage.loadBalancerApiPort;
                  targetPort = 3900;
                  protocol = "TCP";
                }
                {
                  name = "web";
                  port = config.garage.loadBalancerWebPort;
                  targetPort = 3902;
                  protocol = "TCP";
                }
                {
                  name = "admin";
                  port = config.garage.loadBalancerAdminPort;
                  targetPort = 3903;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-api";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-api" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  services = [
                    {
                      name = "garage";
                      port = 3900;
                    }
                  ];
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-web";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-web" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  services = [
                    {
                      name = "garage";
                      port = 3902;
                    }
                  ];
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "garage-admin";
              namespace = "garage";
            };
            spec = {
              entryPoints = [ "garage-admin" ];
              routes = [
                {
                  match = "Host(`${config.garage.host}`)";
                  kind = "Rule";
                  services = [
                    {
                      name = "garage-admin";
                      port = 3903;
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
              name = "garage";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-garage";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
