{
  flake.modules.nixos.garage-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      garageImages = {
        garageImage = pkgs.dockerTools.pullImage {
          imageName = "dxflrs/amd64_garage";
          imageDigest = "sha256:353a3f29291482faa51ef34de76508e0df448d37842eeeef5f0b69a5f9274eb3";
          hash = "sha256-2EwOopTxQ5SkF3RBEiURxZpV/r3inUX/bsPCPEdwbrE=";
          finalImageTag = "v2.6.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.garageImages = garageImages;
        services.k3s = lib.mkIf config.garage.enable {
          images = builtins.attrValues garageImages;
        };
      };
    };
}
