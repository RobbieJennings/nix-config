{
  flake.modules.nixos.prometheus-charts =
    {
      config,
      lib,
      ...
    }:
    let
      prometheusChart = {
        name = "kube-prometheus-stack";
        repo = "https://prometheus-community.github.io/helm-charts";
        version = "96.13.1";
        hash = "sha256-WUiUo7+5UUozS6Pur8YJRvx+pUZpI2n/ZceP1itc4yw=";
      };
    in
    {
      config = lib.mkIf config.monitoring.prometheus.enable {
        services.k3s.autoDeployCharts = {
          prometheus = prometheusChart // {
            targetNamespace = "monitoring";
            createNamespace = true;
          };
        };
      };
    };
}
