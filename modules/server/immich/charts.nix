{
  flake.modules.nixos.immich-charts =
    {
      config,
      lib,
      ...
    }:
    let
      immichChart = {
        name = "immich";
        repo = "oci://ghcr.io/immich-app/immich-charts/immich";
        version = "0.14.0";
        hash = "sha256-zC5xuyLW8+SpoQ8jimH+pXxvQK3sDCLP0dHsIrS6GBo=";
      };
    in
    {
      config = lib.mkIf config.immich.enable {
        services.k3s.autoDeployCharts = {
          immich = immichChart // {
            targetNamespace = "immich";
            createNamespace = true;
          };
        };
      };
    };
}
