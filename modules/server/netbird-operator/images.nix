{
  flake.modules.nixos.netbird-operator-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      netbirdImages = {
        operatorImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/netbirdio/netbird-operator";
          imageDigest = "sha256:e169c9ad4f144cef928030b5ec2076d7ed812bdb18a51452979c8ee72a088d25";
          hash = "sha256-szxcbUwSonUTJnRaVWjoAawrCz0gDlnoans0ry9bGBY=";
          finalImageTag = "v0.10.0";
          arch = "amd64";
        };
        routerImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/netbirdio/netbird";
          imageDigest = "sha256:bcdc996fb0435aecc41f9cd25862424e899ede8842b9d71ea85b89e35796a74c";
          hash = "sha256-VTP//jl5F/gw70a+9/pdk2T1MGCwEUIJc3SwiJKBTEU=";
          finalImageTag = "0.85.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.netbirdImages = netbirdImages;
        services.k3s = lib.mkIf config.netbird-operator.enable {
          images = builtins.attrValues netbirdImages;
        };
      };
    };
}
