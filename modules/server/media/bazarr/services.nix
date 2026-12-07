{
  flake.modules.nixos.bazarr-services =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.bazarr = {
        loadBalancerIP = lib.mkOption {
          type = lib.types.str;
          default = "192.168.1.202";
          description = "MetalLB IP address for Bazarr";
        };
        loadBalancerPort = lib.mkOption {
          type = lib.types.int;
          default = 6767;
          description = "MetalLB port for Bazarr";
        };
      };

      config = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
        services.k3s.manifests.bazarr.content = [
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "bazarr-lb";
              namespace = "media";
              annotations = {
                "metallb.io/address-pool" = "default";
                "metallb.io/allow-shared-ip" = "media";
              };
            };
            spec = {
              type = "LoadBalancer";
              loadBalancerIP = config.media-server.bazarr.loadBalancerIP;
              selector = {
                "app" = "bazarr";
              };
              ports = [
                {
                  name = "http";
                  port = config.media-server.bazarr.loadBalancerPort;
                  targetPort = 6767;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "v1";
            kind = "Service";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              type = "ClusterIP";
              selector = {
                "app" = "bazarr";
              };
              ports = [
                {
                  name = "http";
                  port = 80;
                  targetPort = 6767;
                  protocol = "TCP";
                }
              ];
            };
          }
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkResource";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              networkRouterRef = {
                name = "homelab";
                namespace = "netbird";
              };
              serviceRef.name = "bazarr";
              groups = [ { name = "All"; } ];
            };
          }
        ];
      };
    };
}
