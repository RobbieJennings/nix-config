{
  flake.modules.nixos.jellyfin-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      jellyfinImages = {
        jellyfinImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/jellyfin";
          imageDigest = "sha256:934dee66596a9e6c81ea838cb9c436ca22f6fa34642c2b87ca1b36c8e975e924";
          hash = "sha256-EuPob+FhUN/StUsqpN6kN7/R02OSe2A2zlhUIaGu0Pg=";
          finalImageTag = "12.4ubu2604-ls66";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.jellyfinImages = jellyfinImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.jellyfin.enable) {
          images = builtins.attrValues jellyfinImages;
        };
      };
    };
}
