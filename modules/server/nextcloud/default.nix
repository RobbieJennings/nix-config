{
  self,
  ...
}:
{
  flake.modules.nixos.nextcloud =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.nextcloud-charts
        self.modules.nixos.nextcloud-images
        self.modules.nixos.nextcloud-settings
        self.modules.nixos.nextcloud-postgres
        self.modules.nixos.nextcloud-valkey
        self.modules.nixos.nextcloud-services
        self.modules.nixos.nextcloud-ingress
        self.modules.nixos.nextcloud-persistence
        self.modules.nixos.nextcloud-secrets
      ];

      options.nextcloud = {
        enable = lib.mkEnableOption "nextcloud helm chart on k3s";
      };
    };
}
