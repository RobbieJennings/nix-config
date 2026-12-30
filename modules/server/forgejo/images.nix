{
  flake.modules.nixos.forgejo-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      forgejoImages = {
        forgejoImage = pkgs.dockerTools.pullImage {
          imageName = "code.forgejo.org/forgejo/forgejo";
          imageDigest = "sha256:721c0b67b67233cb5055ecd9203867aeb96a55d6a40b9011636649ee709ca9c9";
          hash = "sha256-V4i0rFRdt3PiAd/xjcXsmtNelfurpLJIyirUW8erlE8=";
          finalImageTag = "17.0.5-rootless";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.forgejoImages = forgejoImages;
        services.k3s = lib.mkIf config.forgejo.enable {
          images = builtins.attrValues forgejoImages;
        };
      };
    };
}
