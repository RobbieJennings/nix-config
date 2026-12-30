{
  flake.modules.nixos.audiobookshelf-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      audiobookshelfImages = {
        audiobookshelfImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/advplyr/audiobookshelf";
          imageDigest = "sha256:75bb72d40f0bc36791f24c3a1aef95cd4ddab3e1e39ad5eab9ea4fca91a9ef69";
          hash = "sha256-yF7UjVcrRuGcUVHJJFym8OniiPl2CFlVxIGzmx3gdwg=";
          finalImageTag = "3.0.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.audiobookshelfImages = audiobookshelfImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.audiobookshelf.enable) {
          images = builtins.attrValues audiobookshelfImages;
        };
      };
    };
}
