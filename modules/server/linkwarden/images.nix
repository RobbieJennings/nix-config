{
  flake.modules.nixos.linkwarden-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      linkwardenImages = {
        linkwardenImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/linkwarden/linkwarden";
          imageDigest = "sha256:10136c166f73e45e7db677bec1a8051353fff44dbef45875621719464f52da0d";
          hash = "sha256-QEkjE6DaV2ZFYyRzKUjw1uoSpylgkp2g3KEqMsAtHYs=";
          finalImageTag = "v2.18.0";
          arch = "amd64";
        };
        meilisearchImage = pkgs.dockerTools.pullImage {
          imageName = "getmeili/meilisearch";
          imageDigest = "sha256:b157ba34b1b66bd0a9bfe88a67b50bcd75048a33eea23d5b3a421b42de9fcc64";
          hash = "sha256-Mh/uUrWQaUvTN3hPm5KDL9xrpJWhkxRKXq38zWdC6qg=";
          finalImageTag = "v1.60.2";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.linkwardenImages = linkwardenImages;
        services.k3s = lib.mkIf config.linkwarden.enable {
          images = builtins.attrValues linkwardenImages;
        };
      };
    };
}
