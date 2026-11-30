{
  self,
  ...
}:
{
  flake.modules.nixos.cert-manager =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.cert-manager-charts
        self.modules.nixos.cert-manager-images
        self.modules.nixos.cert-manager-settings
      ];

      options.cert-manager = {
        enable = lib.mkEnableOption "Cert-manager helm chart on k3s";
      };
    };
}
