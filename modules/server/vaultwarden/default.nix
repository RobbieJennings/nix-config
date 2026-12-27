{
  self,
  ...
}:
{
  flake.modules.nixos.vaultwarden =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.vaultwarden-namespace
        self.modules.nixos.vaultwarden-images
        self.modules.nixos.vaultwarden-deployment
        self.modules.nixos.vaultwarden-services
        self.modules.nixos.vaultwarden-ingress
        self.modules.nixos.vaultwarden-persistence
        self.modules.nixos.vaultwarden-secrets
      ];

      options.vaultwarden = {
        enable = lib.mkEnableOption "Vaultwarden deployment on k3s";
      };
    };
}
