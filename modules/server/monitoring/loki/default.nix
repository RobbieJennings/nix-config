{
  self,
  ...
}:
{
  flake.modules.nixos.loki =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.loki-charts
        self.modules.nixos.loki-images
        self.modules.nixos.loki-settings
        self.modules.nixos.loki-services
        self.modules.nixos.loki-persistence
        self.modules.nixos.loki-secrets
      ];

      options.monitoring.loki = {
        enable = lib.mkEnableOption "Loki helm chart on k3s";
      };
    };
}
