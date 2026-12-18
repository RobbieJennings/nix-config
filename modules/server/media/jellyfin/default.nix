{
  self,
  ...
}:
{
  flake.modules.nixos.jellyfin =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.jellyfin-images
        self.modules.nixos.jellyfin-persistence
        self.modules.nixos.jellyfin-deployment
        self.modules.nixos.jellyfin-services
        self.modules.nixos.jellyfin-ingress
        self.modules.nixos.jellyfin-plugins
      ];

      options.media-server.jellyfin = {
        enable = lib.mkEnableOption "Jellyfin deployment on k3s";
      };
    };
}
