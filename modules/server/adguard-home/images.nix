{
  flake.modules.nixos.adguard-home-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      adguardHomeImages = {
        adguardHomeImage = pkgs.dockerTools.pullImage {
          imageName = "adguard/adguardhome";
          imageDigest = "sha256:3b4649c9b1488ba0f4aca57c9a054bf70af1d712d34accd061c7d6fb7e450eb5";
          hash = "sha256-gyRIbYRjQnyqj1tt4SMrFRrMHykjOD4a3q2IlX86hUY=";
          finalImageTag = "v1.0.3";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.adguardHomeImages = adguardHomeImages;
        services.k3s = lib.mkIf config.adguard-home.enable {
          images = builtins.attrValues adguardHomeImages;
        };
      };
    };
}
