{
  self,
  ...
}:
{
  flake.modules.nixos.immich =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.immich-charts
        self.modules.nixos.immich-images
        self.modules.nixos.immich-settings
        self.modules.nixos.immich-postgres
        self.modules.nixos.immich-valkey
        self.modules.nixos.immich-services
        self.modules.nixos.immich-ingress
        self.modules.nixos.immich-persistence
        self.modules.nixos.immich-secrets
      ];

      options.immich = {
        enable = lib.mkEnableOption "Immich helm chart on k3s";
      };
    };
}
