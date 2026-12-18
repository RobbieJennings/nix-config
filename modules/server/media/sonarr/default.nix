{
  self,
  ...
}:
{
  flake.modules.nixos.sonarr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.sonarr-images
        self.modules.nixos.sonarr-persistence
        self.modules.nixos.sonarr-deployment
        self.modules.nixos.sonarr-services
        self.modules.nixos.sonarr-ingress
      ];

      options.media-server.sonarr = {
        enable = lib.mkEnableOption "Sonarr deployment on k3s";
      };
    };
}
