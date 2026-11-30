{
  self,
  ...
}:
{
  flake.modules.nixos.shelfmark =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.shelfmark-images
        self.modules.nixos.shelfmark-persistence
        self.modules.nixos.shelfmark-deployment
        self.modules.nixos.shelfmark-services
      ];

      options.media-server.shelfmark = {
        enable = lib.mkEnableOption "Shelfmark deployment on k3s";
      };
    };
}
