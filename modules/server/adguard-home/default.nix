{
  self,
  ...
}:
{
  flake.modules.nixos.adguard-home =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.adguard-home-namespace
        self.modules.nixos.adguard-home-images
        self.modules.nixos.adguard-home-deployment
        self.modules.nixos.adguard-home-services
        self.modules.nixos.adguard-home-ingress
        self.modules.nixos.adguard-home-persistence
        self.modules.nixos.adguard-home-secrets
      ];

      options.adguard-home = {
        enable = lib.mkEnableOption "AdGuard Home deployment on k3s";
      };
    };
}
