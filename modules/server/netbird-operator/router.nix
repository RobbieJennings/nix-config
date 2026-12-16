{
  self,
  ...
}:
{
  flake.modules.nixos.netbird-operator-router =
    {
      config,
      lib,
      ...
    }:
    {
      options.netbird-operator = {
        routerResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for Netbird Router";
        };
        dnsZone = lib.mkOption {
          type = lib.types.str;
          default = "homelab.robbiejennings.com";
          description = "DNS Zone used by Netbird";
        };
      };

      config = lib.mkIf config.netbird-operator.enable {
        services.k3s.autoDeployCharts.netbird-operator.extraDeploy = [
          {
            apiVersion = "netbird.io/v1alpha1";
            kind = "NetworkRouter";
            metadata = {
              name = "homelab";
              namespace = "netbird";
            };
            spec = {
              dnsZoneRef.name = config.netbird-operator.dnsZone;
              workloadOverride = {
                replicas = 1;
                podTemplate.spec.containers = [
                  {
                    name = "netbird";
                    resources = config.netbird-operator.routerResources;
                  }
                ];
              };
            };
          }
        ];
      };
    };
}
