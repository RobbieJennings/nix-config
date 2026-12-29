{
  flake.modules.nixos.cert-manager-charts =
    {
      config,
      lib,
      ...
    }:
    let
      certManagerChart = {
        name = "cert-manager";
        repo = "oci://quay.io/jetstack/charts/cert-manager";
        version = "v1.22.0";
        hash = "sha256-Migqd3rWpXGZYNyXkod1IL+iCd1TROJ/ZChg8ovRkwE=";
      };
    in
    {
      config = lib.mkIf config.cert-manager.enable {
        services.k3s.autoDeployCharts = {
          cert-manager = certManagerChart // {
            targetNamespace = "cert-manager";
            createNamespace = true;
          };
        };
      };
    };
}
