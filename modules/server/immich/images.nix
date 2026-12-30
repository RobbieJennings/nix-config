{
  flake.modules.nixos.immich-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      immichImages = {
        immichImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/immich-app/immich-server";
          imageDigest = "sha256:f77527b0defb6cb2a031913d654664096258383d80888cae77c15661b9593907";
          hash = "sha256-QShffS6jCqVqGnD2Q+1j/XEyyV0i12wIRnuce/1wmd0=";
          finalImageTag = "v4.0.1";
          arch = "amd64";
        };
        immichMachineLearningImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/immich-app/immich-machine-learning";
          imageDigest = "sha256:0d8d2f2fcb6da353f4b1ed033300f96748b4a22153bea0d7c47f95053637ccc5";
          hash = "sha256-wVspRLra/HGAKuwgzawLdTDhT+SbZo3u4xKkleJhu0Q=";
          finalImageTag = "v4.0.1-openvino";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.immichImages = immichImages;
        services.k3s = lib.mkIf config.immich.enable {
          images = builtins.attrValues immichImages;
        };
      };
    };
}
