{
  self,
  ...
}:
{
  flake.modules.nixos.netbird-operator =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.netbird-operator-charts
        self.modules.nixos.netbird-operator-images
        self.modules.nixos.netbird-operator-settings
        self.modules.nixos.netbird-operator-secrets
        self.modules.nixos.netbird-operator-router
      ];

      options.netbird-operator = {
        enable = lib.mkEnableOption "Netbird operator helm chart on k3s";
      };
    };
}
