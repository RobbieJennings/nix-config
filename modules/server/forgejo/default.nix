{
  self,
  ...
}:
{
  flake.modules.nixos.forgejo =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.forgejo-charts
        self.modules.nixos.forgejo-images
        self.modules.nixos.forgejo-settings
        self.modules.nixos.forgejo-postgres
        self.modules.nixos.forgejo-valkey
        self.modules.nixos.forgejo-services
        self.modules.nixos.forgejo-ingress
        self.modules.nixos.forgejo-persistence
        self.modules.nixos.forgejo-secrets
      ];

      options.forgejo = {
        enable = lib.mkEnableOption "forgejo helm chart on k3s";
      };
    };
}
