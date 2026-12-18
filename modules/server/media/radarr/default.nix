{
  self,
  ...
}:
{
  flake.modules.nixos.radarr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.radarr-images
        self.modules.nixos.radarr-persistence
        self.modules.nixos.radarr-deployment
        self.modules.nixos.radarr-services
        self.modules.nixos.radarr-ingress
      ];

      options.media-server.radarr = {
        enable = lib.mkEnableOption "Radarr deployment on k3s";
      };
    };
}
