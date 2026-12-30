{
  flake.modules.nixos.intel-gpu-plugin =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      chart = {
        name = "intel-device-plugins-gpu";
        repo = "https://intel.github.io/helm-charts";
        version = "0.37.3";
        hash = "sha256-ybyYTgqA9c7xDvHsTY/HFR+l0s47NathOM+KcznRMts=";
      };
      intelGpuPluginImages = {
        intelGpuPluginImage = pkgs.dockerTools.pullImage {
          imageName = "intel/intel-gpu-plugin";
          imageDigest = "sha256:020e26fc01a9f22431af8e51b97506767a32f7e50599057546611d8399a0b28b";
          hash = "sha256-ygM6Op5c7LaMVGQQXre8gCHwsx5o8iDWDxsLs4+qdSM=";
          finalImageTag = "0.37.3";
          arch = "amd64";
        };
      };
    in
    {
      options.intel-device-plugins = {
        gpu.enable = lib.mkEnableOption "Intel GPU plugin for Kubernetes";
      };

      config = lib.mkIf config.intel-device-plugins.gpu.enable {
        services.k3s = {
          images = builtins.attrValues intelGpuPluginImages;
          autoDeployCharts.intel-gpu-plugin = chart // {
            targetNamespace = "intel-device-plugins-operator";
            createNamespace = true;
            values = {
              image = {
                hub = "intel";
                tag = intelGpuPluginImages.intelGpuPluginImage.imageTag;
              };
              sharedDevNum = 3;
            };
          };
        };
      };
    };
}
