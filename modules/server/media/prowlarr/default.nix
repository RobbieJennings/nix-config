{
  self,
  ...
}:
{
  flake.modules.nixos.prowlarr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.prowlarr-images
        self.modules.nixos.prowlarr-persistence
        self.modules.nixos.prowlarr-deployment
        self.modules.nixos.prowlarr-services
        self.modules.nixos.prowlarr-ingress
      ];

      options.media-server.prowlarr = {
        enable = lib.mkEnableOption "Prowlarr deployment on k3s";
      };
    };
}
