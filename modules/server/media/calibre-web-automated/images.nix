{
  flake.modules.nixos.calibre-web-automated-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      calibreWebAutomatedImages = {
        calibreWebAutomatedImage = pkgs.dockerTools.pullImage {
          imageName = "crocodilestick/calibre-web-automated";
          imageDigest = "sha256:96b653d693a644ef3d6daae5705b363df7db859ba0cc9c486467ee0c96262dec";
          hash = "sha256-Al8gS40qIDMKpzH8/K+veq/4u+p6POrScC95E8RaS1A=";
          finalImageTag = "v5.0.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.calibreWebAutomatedImages = calibreWebAutomatedImages;
        services.k3s =
          lib.mkIf (config.media-server.enable && config.media-server.calibre-web-automated.enable)
            {
              images = builtins.attrValues calibreWebAutomatedImages;
            };
      };
    };
}
