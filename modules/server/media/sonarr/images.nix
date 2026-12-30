{
  flake.modules.nixos.sonarr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      sonarrImages = {
        sonarrImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/sonarr";
          imageDigest = "sha256:d6bac2bcea29983e4588289bfcea8264639a7f2fce5d2a71af2c4283c15e9293";
          hash = "sha256-mPtrBsu1GPPrLXh60HV3mD+THVJEvOtfzW32AnisdYM=";
          finalImageTag = "4.0.20.3014-ls11";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.sonarrImages = sonarrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.sonarr.enable) {
          images = builtins.attrValues sonarrImages;
        };
      };
    };
}
