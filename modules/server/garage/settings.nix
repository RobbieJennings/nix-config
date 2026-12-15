{
  self,
  ...
}:
{
  flake.modules.nixos.garage-settings =
    {
      config,
      lib,
      ...
    }:
    {
      options.garage = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appSmall;
          description = "Resource profile for Garage";
        };
      };

      config = lib.mkIf config.garage.enable {
        services.k3s.autoDeployCharts.garage.values = {
          image = {
            repository = config._module.args.garageImages.garageImage.imageName;
            tag = config._module.args.garageImages.garageImage.imageTag;
          };
          service.admin.enabled = true;
          garage.replicationFactor = 1;
          deployment.replicaCount = 1;
          persistence = {
            enabled = true;
            meta.storageClass = "";
            data.storageClass = "";
          };
          resources = config.garage.resources;
          environment = [
            {
              name = "GARAGE_ADMIN_TOKEN";
              valueFrom.secretKeyRef = {
                name = "garage-secrets";
                key = "ADMIN_API_KEY";
              };
            }
          ];
        };
      };
    };
}
