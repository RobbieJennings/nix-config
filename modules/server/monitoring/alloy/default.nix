{
  self,
  ...
}:
{
  flake.modules.nixos.alloy =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.alloy-charts
        self.modules.nixos.alloy-images
        self.modules.nixos.alloy-settings
        self.modules.nixos.alloy-services
        self.modules.nixos.alloy-ingress
      ];

      options.monitoring.alloy = {
        enable = lib.mkEnableOption "Alloy helm chart on k3s";
      };
    };
}
