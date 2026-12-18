{
  self,
  ...
}:
{
  flake.modules.nixos.garage =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.garage-charts
        self.modules.nixos.garage-images
        self.modules.nixos.garage-settings
        self.modules.nixos.garage-services
        self.modules.nixos.garage-ingress
        self.modules.nixos.garage-persistence
        self.modules.nixos.garage-secrets
      ];

      options.garage = {
        enable = lib.mkEnableOption "garage helm chart on k3s";
      };
    };
}
