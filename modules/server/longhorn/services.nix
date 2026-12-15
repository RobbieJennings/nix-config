{
  flake.modules.nixos.longhorn-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.longhorn = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.201";
          description = "MetalLB IP address for Longhorn";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 80;
          description = "MetalLB port for Longhorn";
        };
        host = lib.mkOption {
          type = lib.types.str;
          default = "longhorn.${config.netbird-operator.dnsZone}";
          description = "Hostname for Longhorn";
        };
      };
      config.services.k3s = lib.mkIf config.longhorn.enable {
        traefikHelmValues = {
          ports.longhorn-http = {
            port = 9089;
            exposedPort = 80;
            expose = {
              default = false;
              longhorn = true;
            };
          };
          service.additionalServices.longhorn.spec.type = "ClusterIP";
        };
        autoDeployCharts.longhorn.extraDeploy = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "longhorn-lb";
              namespace = "longhorn-system";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.longhorn.loadBalancerIP;
              selector = {
                "app.kubernetes.io/name" = "longhorn";
                "app.kubernetes.io/instance" = "longhorn";
                "app" = "longhorn-ui";
              };
              ports = [
                {
                  name = "http";
                  port = config.longhorn.loadBalancerPort;
                  targetPort = 8000;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "longhorn";
              namespace = "longhorn-system";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app.kubernetes.io/name" = "longhorn";
                "app.kubernetes.io/instance" = "longhorn";
                "app" = "longhorn-ui";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 8000;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "traefik.io/v1alpha1";
            kind = "IngressRoute";
            metadata = {
              name = "longhorn";
              namespace = "longhorn-system";
            };
            spec = {
              entryPoints = [ "longhorn-http" ];
              routes = [
                {
                  match = "Host(`${config.longhorn.host}`)";
                  kind = "Rule";
                  # middlewares = [ { name = "your-middleware"; } ];
                  services = [
                    {
                      name = "longhorn";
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
              name = "longhorn";
              namespace = "kube-system";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "traefik-longhorn";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
