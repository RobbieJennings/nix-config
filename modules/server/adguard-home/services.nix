{
  flake.modules.nixos.adguard-home-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.adguard-home = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.211";
          description = "MetalLB IP address for AdGuard Home DNS";
        };
        loadBalancerDnsPort = lib.mkOption {
          type = lib.types.int;
          default = 53;
          description = "MetalLB DNS port for AdGuard Home";
        };
        loadBalancerWebSetupPort = lib.mkOption {
          type = lib.types.int;
          default = 3000;
          description = "MetalLB AdGuard Home initial web setup port";
        };
        loadBalancerHttpPort = lib.mkOption {
          type = lib.types.int;
          default = 80;
          description = "MetalLB AdGuard Home web dashboard";
        };
      };

      config.services.k3s = lib.mkIf config.adguard-home.enable {
        manifests.adguard-home.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "adguard-home-lb";
              namespace = "adguard-home";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.adguard-home.loadBalancerIP;
              selector = {
                app = "adguard-home";
              };
              ports = [
                {
                  name = "dns-tcp";
                  port = config.adguard-home.loadBalancerDnsPort;
                  targetPort = 53;
                  protocol = "TCP";
                }
                {
                  name = "dns-udp";
                  port = config.adguard-home.loadBalancerDnsPort;
                  targetPort = 53;
                  protocol = "UDP";
                }
                {
                  name = "web-setup";
                  port = config.adguard-home.loadBalancerWebSetupPort;
                  targetPort = 3000;
                  protocol = "TCP";
                }
                {
                  name = "http";
                  port = config.adguard-home.loadBalancerHttpPort;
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
              name = "adguard-home-dns";
              namespace = "adguard-home";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "adguard-home";
              };
              ports = [
                {
                  name = "dns-tcp";
                  port = 53;
                  targetPort = 53;
                  protocol = "TCP";
                }
                {
                  name = "dns-udp";
                  port = 53;
                  targetPort = 53;
                  protocol = "UDP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "adguard-home";
              namespace = "adguard-home";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                app = "adguard-home";
              };
              ports = [
                {
                  name = "web-setup";
                  port = 3000;
                  targetPort = 3000;
                  protocol = "TCP";
                }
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
