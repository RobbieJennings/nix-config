{
  flake.modules.nixos.lidarr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      lidarrImages = {
        lidarrImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/lidarr";
          imageDigest = "sha256:a41dc107e2ef71a8f6dd4dffb0e3d996dbdf1861203198f59b8a522953d1e77d";
          hash = "sha256-1qCUoQM39WkK0ticuZ7Snfk/8wo6bkYSymZ2c9nQ7wY=";
          finalImageTag = "3.1.6.5079-ls54";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.lidarrImages = lidarrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.lidarr.enable) {
          images = builtins.attrValues lidarrImages;
        };
      };
    };
}
