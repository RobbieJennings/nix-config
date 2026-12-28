{
  flake.modules.nixos.linkwarden-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.213";
          description = "MetalLB IP address for Linkwarden";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 3000;
          description = "MetalLB port for Linkwarden";
        };
      };

      config.services.k3s = lib.mkIf config.linkwarden.enable {
        manifests.linkwarden.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "linkwarden-lb";
              namespace = "linkwarden";
              annotations = {
                "metallb.io/address-pool" = "default";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.linkwarden.loadBalancerIP;
              selector.app = "linkwarden";
              ports = [
                {
                  name = "http";
                  port = config.linkwarden.loadBalancerPort;
                  targetPort = 3000;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "linkwarden";
              namespace = "linkwarden";
            };
            spec = {
              type = "ClusterIP";
              selector.app = "linkwarden";
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 3000;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "linkwarden-meilisearch";
              namespace = "linkwarden";
            };
            spec = {
              type = "ClusterIP";
              selector.app = "linkwarden-meilisearch";
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 7700;
                  protocol = "TCP";
                }
              ];
            };
          }
        ];
      };
    };
}
