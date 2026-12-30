{
  flake.modules.nixos.shelfmark-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      shelfmarkImages = {
        shelfmarkImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/calibrain/shelfmark";
          imageDigest = "sha256:6dfa08d02fa72876f3420d39ab482dbe9613a09998d00048dd9ae26b5a297267";
          hash = "sha256-2x0Zr+wxFqc02J5qT5eop2Np/l0XTdLBh0jgtVSVsgg=";
          finalImageTag = "v1.9.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.shelfmarkImages = shelfmarkImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.shelfmark.enable) {
          images = builtins.attrValues shelfmarkImages;
        };
      };
    };
}
