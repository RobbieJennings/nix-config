{
  flake.modules.nixos.grafana-charts =
    {
      config,
      lib,
      ...
    }:
    let
      grafanaChart = {
        name = "grafana";
        repo = "https://grafana-community.github.io/helm-charts";
        version = "15.7.1";
        hash = "sha256-go9sjDTRgZPr5a9KUTIylGNhe9fh81fnD2XJtwTWq/k=";
      };
    in
    {
      config = lib.mkIf config.monitoring.grafana.enable {
        services.k3s.autoDeployCharts = {
          grafana = grafanaChart // {
            targetNamespace = "monitoring";
            createNamespace = true;
          };
        };
      };
    };
}
