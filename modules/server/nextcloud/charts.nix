{
  flake.modules.nixos.nextcloud-charts =
    {
      config,
      lib,
      ...
    }:
    let
      nextcloudChart = {
        name = "nextcloud";
        repo = "https://nextcloud.github.io/helm";
        version = "9.4.7";
        hash = "sha256-uV/4WVoNkFCauf41EpYaFFvd2hiYXSRTaRn0ymlh3GE=";
      };
    in
    {
      config = lib.mkIf config.nextcloud.enable {
        services.k3s.autoDeployCharts = {
          nextcloud = nextcloudChart // {
            targetNamespace = "nextcloud";
            createNamespace = true;
          };
        };
      };
    };
}
