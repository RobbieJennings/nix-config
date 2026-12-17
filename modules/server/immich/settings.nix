{
  self,
  ...
}:
{
  flake.modules.nixos.immich-settings =
    {
      config,
      lib,
      ...
    }:
    {
      options.immich = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appLarge;
          description = "Resource profile for Immich";
        };
        machineLearningResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appLarge;
          description = "Resource profile for Immich machine learning container";
        };
      };

      config = lib.mkIf config.immich.enable {
        services.k3s.autoDeployCharts.immich.values = {
          service.main.enabled = false;
          server.controllers.main.containers.main = {
            image = {
              repository = config._module.args.immichImages.immichImage.imageName;
              tag = config._module.args.immichImages.immichImage.imageTag;
            };
            env = {
              DB_HOSTNAME = "immich-postgres-rw";
              DB_DATABASE_NAME = "immich";
              DB_USERNAME = {
                valueFrom = {
                  secretKeyRef = {
                    name = "immich-secrets";
                    key = "username";
                  };
                };
              };
              DB_PASSWORD = {
                valueFrom = {
                  secretKeyRef = {
                    name = "immich-secrets";
                    key = "password";
                  };
                };
              };
              REDIS_HOSTNAME = "immich-valkey";
              REDIS_PORT = "6379";
              REDIS_USERNAME = "immich";
              REDIS_PASSWORD = {
                valueFrom = {
                  secretKeyRef = {
                    name = "immich-secrets";
                    key = "valkey-password";
                  };
                };
              };
            };
            resources = config.immich.resources;
          };
          immich.persistence.library.existingClaim = "immich-pvc";
          machine-learning.controllers.main.containers.main = {
            image = {
              repository = config._module.args.immichImages.immichMachineLearningImage.imageName;
              tag = config._module.args.immichImages.immichMachineLearningImage.imageTag;
            };
            resources = lib.recursiveUpdate config.immich.machineLearningResources {
              requests."gpu.intel.com/i915" = 1;
              limits."gpu.intel.com/i915" = 1;
            };
          };
        };
      };
    };
}
