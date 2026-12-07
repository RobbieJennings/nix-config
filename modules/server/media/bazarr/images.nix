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
          imageDigest = "sha256:77e30b8d0b2c2c5e23b011bb14b37ca590f17627bf2f0b4852323a3e6acd3ec6";
          hash = "sha256-Lc71SmWWbug6KyI0Yu9hIZodJs8lxyZg8Ihu07ut4PQ=";
          finalImageTag = "v1.6.2-ls375";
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
