{
  flake.modules.nixos.vaultwarden-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      vaultwardenImages = {
        vaultwardenImage = pkgs.dockerTools.pullImage {
          imageName = "vaultwarden/server";
          imageDigest = "sha256:56a42f2a8c00a9cdc4ba9e4bcbbe752799d2fa602544b380aa487ca1013ff950";
          hash = "sha256-W360iaWymGNftXjR3jg++iRtEs0varpD7MiJiDMjakg=";
          finalImageTag = "1.38.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.vaultwardenImages = vaultwardenImages;
        services.k3s = lib.mkIf config.vaultwarden.enable {
          images = builtins.attrValues vaultwardenImages;
        };
      };
    };
}
