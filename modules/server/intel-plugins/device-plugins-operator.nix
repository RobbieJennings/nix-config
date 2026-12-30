{
  self,
  ...
}:
{
  flake.modules.nixos.intel-device-plugins-operator =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      chart = {
        name = "intel-device-plugins-operator";
        repo = "https://intel.github.io/helm-charts";
        version = "0.37.3";
        hash = "sha256-11N6qfAfxa/fuB/6KJEEzkNS7ehe3dhZbS1P4QKQ0Ds=";
      };
      intelDevicePluginOperatorImages = {
        intelDevicePluginOperatorImage = pkgs.dockerTools.pullImage {
          imageName = "intel/intel-deviceplugin-operator";
          imageDigest = "sha256:101d61aa9573a451c4fb1274a4032f20eae95022f7a880ebaf947d7204d98f53";
          hash = "sha256-2PH+jJRbQU9BCEFxgUj9s0qYDZsiDVCm7k0vdJ5etCM=";
          finalImageTag = "0.37.3";
          arch = "amd64";
        };
      };
    in
    {
      options.intel-device-plugins = {
        operator.enable = lib.mkEnableOption "Intel Device Plugins Operator";
        operatorResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraSmall;
          description = "Resource profile for Intel device plugin operator";
        };
      };

      config = lib.mkIf config.intel-device-plugins.operator.enable {
        services.k3s = {
          images = builtins.attrValues intelDevicePluginOperatorImages;
          autoDeployCharts.intel-device-plugins-operator = chart // {
            targetNamespace = "intel-device-plugins-operator";
            createNamespace = true;
            values = {
              manager = {
                image = {
                  hub = "intel";
                  tag = intelDevicePluginOperatorImages.intelDevicePluginOperatorImage.imageTag;
                };
              };
              resources = config.intel-device-plugins.operatorResources;
            };
          };
        };
      };
    };
}
