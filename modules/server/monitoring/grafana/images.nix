{
  flake.modules.nixos.grafana-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      grafanaImages = {
        grafanaImage = pkgs.dockerTools.pullImage {
          imageName = "grafana/grafana";
          imageDigest = "sha256:5733544633c2af3000acf7cb689848aaa9a87f8562d15e3f27b3f0f1341263a7";
          hash = "sha256-BmMSuanaUacG8hpjZOXMLJH16sBez/CifNWPRNsa6IA=";
          finalImageTag = "13.4.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.grafanaImages = grafanaImages;
        services.k3s = lib.mkIf config.monitoring.grafana.enable {
          images = builtins.attrValues grafanaImages;
        };
      };
    };
}
