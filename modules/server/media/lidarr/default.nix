{
  self,
  ...
}:
{
  flake.modules.nixos.lidarr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.lidarr-images
        self.modules.nixos.lidarr-persistence
        self.modules.nixos.lidarr-deployment
        self.modules.nixos.lidarr-services
        self.modules.nixos.lidarr-ingress
      ];

      options.media-server.lidarr = {
        enable = lib.mkEnableOption "Lidarr deployment on k3s";
      };
    };
}
