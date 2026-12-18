{
  self,
  ...
}:
{
  flake.modules.nixos.grafana =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.grafana-charts
        self.modules.nixos.grafana-images
        self.modules.nixos.grafana-settings
        self.modules.nixos.grafana-services
        self.modules.nixos.grafana-ingress
        self.modules.nixos.grafana-persistence
        self.modules.nixos.grafana-secrets
      ];

      options.monitoring.grafana = {
        enable = lib.mkEnableOption "Grafana helm chart on k3s";
      };
    };
}
