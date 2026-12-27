{
  flake.modules.nixos.vaultwarden-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.vaultwarden = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.212";
          description = "MetalLB IP address for Vaultwarden";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 80;
          description = "MetalLB port for Vaultwarden";
        };
      };

      config.services.k3s = lib.mkIf config.vaultwarden.enable {
        manifests.vaultwarden.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "vaultwarden-lb";
              namespace = "vaultwarden";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.vaultwarden.loadBalancerIP;
              selector = {
                app = "vaultwarden";
              };
              ports = [
                {
                  name = "http";
                  port = config.vaultwarden.loadBalancerPort;
                  targetPort = 80;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "vaultwarden";
              namespace = "vaultwarden";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "vaultwarden";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 80;
                  protocol = "TCP";
                }
              ];
            };
          }
        ];
      };
    };
}
