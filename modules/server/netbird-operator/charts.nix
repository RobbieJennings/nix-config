{
  flake.modules.nixos.netbird-operator-charts =
    {
      config,
      lib,
      ...
    }:
    let
      netbirdOperatorChart = {
        name = "netbird-operator";
        repo = "oci://ghcr.io/netbirdio/helm-charts/netbird-operator";
        version = "0.10.0";
        hash = "sha256-NO2IFLb9IKErc8VIcjwHG9vpfEnevUWTTr0zCLTJJEw=";
      };
    in
    {
      config = lib.mkIf config.netbird-operator.enable {
        services.k3s.autoDeployCharts = {
          netbird-operator = netbirdOperatorChart // {
            targetNamespace = "netbird";
            createNamespace = true;
          };
        };
      };
    };
}
