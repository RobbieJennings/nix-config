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
      };

      config.services.k3s = lib.mkIf config.nextcloud.enable {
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
            apiVersion = "v1";
            kind = "ConfigMap";
            metadata = {
              name = "coredns-custom";
              namespace = "kube-system";
            };
            data."nextcloud.override" = ''
              rewrite name exact ${config.nextcloud.host} traefik-nextcloud.kube-system.svc.cluster.local
            '';
          }
        ];
      };
    };
}
