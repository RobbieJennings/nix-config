{
  flake.modules.nixos.alloy-charts =
    {
      config,
      lib,
      ...
    }:
    let
      alloyChart = {
        name = "alloy";
        repo = "https://grafana.github.io/helm-charts";
        version = "1.17.0";
        hash = "sha256-4q9LSaParC72cQw+536gW+54WqmUlkuAhkihapDAFHs=";
      };
    in
    {
      config = lib.mkIf config.monitoring.alloy.enable {
        services.k3s.autoDeployCharts = {
          alloy = alloyChart // {
            targetNamespace = "monitoring";
            createNamespace = true;
          };
        };
      };
    };
}
