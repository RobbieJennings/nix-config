{
  flake.modules.nixos.homepage-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      homepageImages = {
        homepageImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/gethomepage/homepage";
          imageDigest = "sha256:4a82cc6e2cd63d709039a9ea8827274751a1bb04575ef354b8f7295c1d5403b3";
          hash = "sha256-arko5+N3Yq31tcwCDIJr6D8W2xm6R04tfz1qb5+pRuI=";
          finalImageTag = "v2.11.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.homepageImages = homepageImages;
        services.k3s = lib.mkIf config.homepage.enable {
          images = builtins.attrValues homepageImages;
        };
      };
    };
}
