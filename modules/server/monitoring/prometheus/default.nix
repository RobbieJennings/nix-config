{
  self,
  ...
}:
{
  flake.modules.nixos.prometheus =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.prometheus-charts
        self.modules.nixos.prometheus-images
        self.modules.nixos.prometheus-settings
        self.modules.nixos.prometheus-persistence
        self.modules.nixos.prometheus-services
        self.modules.nixos.prometheus-ingress
        self.modules.nixos.prometheus-secrets
        self.modules.nixos.prometheus-thanos-compactor
      ];

      options.monitoring.prometheus = {
        enable = lib.mkEnableOption "Prometheus helm chart on k3s";
      };
    };
}
