{
  flake.modules.nixos.loki-charts =
    {
      config,
      lib,
      ...
    }:
    let
      lokiChart = {
        name = "loki";
        repo = "https://grafana-community.github.io/helm-charts";
        version = "22.8.1";
        hash = "sha256-7IT1IT+vxhEDBhpcIU6LJdBPquij766CYjT9gAiNom8=";
      };
    in
    {
      config = lib.mkIf config.monitoring.loki.enable {
        services.k3s.autoDeployCharts = {
          loki = lokiChart // {
            targetNamespace = "monitoring";
            createNamespace = true;
          };
        };
      };
    };
}
