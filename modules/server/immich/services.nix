{
  flake.modules.nixos.immich-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.immich = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.205";
          description = "MetalLB IP address for Immich";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 2283;
          description = "MetalLB port for Immich";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "immich.${config.netbird-operator.dnsZone}";
          description = "Hostname for Immich";
        };
      };

      config.services.k3s = lib.mkIf config.immich.enable {
        traefikHelmValues = {
          ports.immich-http = {
            port = 9088;
            exposedPort = 80;
            expose = {
              default = false;
              immich = true;
            };
          };
          service.additionalServices.immich.spec.type = "ClusterIP";
        };
        autoDeployCharts.immich.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "immich-lb";
              namespace = "immich";
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.immich.loadBalancerIP;
              selector = {
                "app.kubernetes.io/controller" = "main";
                "app.kubernetes.io/instance" = "immich";
                "app.kubernetes.io/name" = "server";
              };
              ports = [
                {
                  name = "http";
                  port = config.immich.loadBalancerPort;
                  targetPort = 2283;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "immich";
              namespace = "immich";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/controller" = "main";
                "app.kubernetes.io/instance" = "immich";
                "app.kubernetes.io/name" = "server";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 2283;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "immich";
              namespace = "immich";
            };
            spec = {
              entryPoints = [ "immich-http" ];
              routes = [
                {
                  match = "Host(`${config.immich.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "immich";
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
              name = "immich";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-immich";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
