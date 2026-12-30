{
  flake.modules.nixos.freshrss-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      freshrssImages = {
        freshrssImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/freshrss";
          imageDigest = "sha256:f54cd78fc48507fe330383e998189b40b33643e31983ac36072a4f569b36c96e";
          hash = "sha256-MSonI5/ozJSB+aVQpCka4lr9vS/gGpDOiWkShZEc4/Y=";
          finalImageTag = "1.31.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.freshrssImages = freshrssImages;
        services.k3s = lib.mkIf config.freshrss.enable {
          images = builtins.attrValues freshrssImages;
        };
      };
    };
}
