{
  self,
  ...
}:
{
  flake.modules.nixos.linkwarden =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.linkwarden-namespace
        self.modules.nixos.linkwarden-images
        self.modules.nixos.linkwarden-deployment
        self.modules.nixos.linkwarden-meilisearch
        self.modules.nixos.linkwarden-postgres
        self.modules.nixos.linkwarden-services
        self.modules.nixos.linkwarden-ingress
        self.modules.nixos.linkwarden-persistence
        self.modules.nixos.linkwarden-secrets
      ];

      options.linkwarden = {
        enable = lib.mkEnableOption "Linkwarden deployment on k3s";
      };
    };
}
