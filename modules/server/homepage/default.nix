{
  self,
  ...
}:
{
  flake.modules.nixos.homepage =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.homepage-images
        self.modules.nixos.homepage-namespace
        self.modules.nixos.homepage-deployment
        self.modules.nixos.homepage-homepage-settings
        self.modules.nixos.homepage-homepage-widgets
        self.modules.nixos.homepage-homepage-services
        self.modules.nixos.homepage-homepage-bookmarks
        self.modules.nixos.homepage-services
        self.modules.nixos.homepage-ingress
        self.modules.nixos.homepage-secrets
      ];

      options.homepage = {
        enable = lib.mkEnableOption "Homepage deployment on k3s";
      };
    };
}
