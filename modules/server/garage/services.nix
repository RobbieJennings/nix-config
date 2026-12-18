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
      };

      config.services.k3s = lib.mkIf config.garage.enable {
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
        ];
      };
    };
}
