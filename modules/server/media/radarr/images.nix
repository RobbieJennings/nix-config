{
  flake.modules.nixos.radarr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      radarrImages = {
        radarrImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/radarr";
          imageDigest = "sha256:19c62708aa10459ab1a71261e0b3d4827f619a08a6b0d9b10deea854b587f25a";
          hash = "sha256-Fazlpfpi0W5KzxDxrhpQdnB3GBVfNaDDEulmO4pW3d4=";
          finalImageTag = "7.1.2.11103-ls333";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.radarrImages = radarrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.radarr.enable) {
          images = builtins.attrValues radarrImages;
        };
      };
    };
}
