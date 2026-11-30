{
  self,
  ...
}:
{
  flake.modules.nixos.transmission =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.transmission-images
        self.modules.nixos.transmission-persistence
        self.modules.nixos.transmission-deployment
        self.modules.nixos.transmission-services
      ];

      options.media-server.transmission = {
        enable = lib.mkEnableOption "Transmission deployment on k3s";
      };
    };
}
