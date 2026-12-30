{
  flake.modules.nixos.prowlarr-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      prowlarrImages = {
        prowlarrImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/prowlarr";
          imageDigest = "sha256:e89b1e7cabe90c1764742170febaaf01bb8feb2e59c1bbcdb76a3db20fd33c3f";
          hash = "sha256-N+GBW4qVn/e0p/icC2G+aVmbyhQE4EnPXX56lH7H6Qg=";
          finalImageTag = "3.2.1.5871-ls174";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.prowlarrImages = prowlarrImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.prowlarr.enable) {
          images = builtins.attrValues prowlarrImages;
        };
      };
    };
}
