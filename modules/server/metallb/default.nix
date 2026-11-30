{
  self,
  ...
}:
{
  flake.modules.nixos.metallb =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.metallb-charts
        self.modules.nixos.metallb-images
        self.modules.nixos.metallb-settings
      ];

      options.metallb = {
        enable = lib.mkEnableOption "Metallb helm chart on k3s";
      };
    };
}
