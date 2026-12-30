{
  flake.modules.nixos.alloy-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      alloyImages = {
        alloyImage = pkgs.dockerTools.pullImage {
          imageName = "grafana/alloy";
          imageDigest = "sha256:b209f37fad4426ba7ce4bc9911a5b4db3d369502543558845c7d3699fd48fb74";
          hash = "sha256-DVRxvpmRQ2QB9WeLe0cR2KQSZFZgbHqbov5TMdT4T1c=";
          finalImageTag = "v1.23.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.alloyImages = alloyImages;
        services.k3s = lib.mkIf config.monitoring.alloy.enable {
          images = builtins.attrValues alloyImages;
        };
      };
    };
}
