{
  flake.modules.nixos.bazarr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      bazarrImages = {
        bazarrImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/bazarr";
          imageDigest = "sha256:492fc7168d647b0e01d4b1ebe4189f5d860aa67f58672cb91ea92bfd450831d9";
          hash = "sha256-K0rz7HTspx2imJEgYhkWra2QtHJgDi4k37vc5hAcK1E=";
          finalImageTag = "v1.6.3-ls379";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.bazarrImages = bazarrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
          images = builtins.attrValues bazarrImages;
        };
      };
    };
}
