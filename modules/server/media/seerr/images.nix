{
  flake.modules.nixos.seerr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      seerrImages = {
        seerrImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/seerr-team/seerr";
          imageDigest = "sha256:aadee014b40e28cf9aa4928bc9d1183a6eb08f8c44d543cddc9efdcb16549be2";
          hash = "sha256-DnUr31XtTkQql3dnshSwdbH5en+ywYT8ab83ApAq8oA=";
          finalImageTag = "v3.5.2";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.seerrImages = seerrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.seerr.enable) {
          images = builtins.attrValues seerrImages;
        };
      };
    };
}
