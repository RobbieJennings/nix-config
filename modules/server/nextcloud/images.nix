{
  flake.modules.nixos.nextcloud-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      nextcloudImages = {
        nextcloudImage = pkgs.dockerTools.pullImage {
          imageName = "nextcloud";
          imageDigest = "sha256:8c1f902eaa3790823facb734357a6697d606ef483a19a9db2b4999635085cfe1";
          hash = "sha256-Bj3pFQSnOvJnL+qngkPe4wuJ5afKEYlkUje0wo5TAIE=";
          finalImageTag = "35.0.4";
          arch = "amd64";
        };
        collaboraImage = pkgs.dockerTools.pullImage {
          imageName = "collabora/code";
          imageDigest = "sha256:4bd55e0ce1d019bd491c661136c69eac51d8e2d0b273ce3d3da33f54f2fc798d";
          hash = "sha256-ifflbbjWA0Paxi76iTudH3hHb7SYU7i4/ZF3GIC44wo=";
          finalImageTag = "26.04.7.1.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.nextcloudImages = nextcloudImages;
        services.k3s = lib.mkIf config.nextcloud.enable {
          images = builtins.attrValues nextcloudImages;
        };
      };
    };
}
