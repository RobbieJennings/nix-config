{
  self,
  ...
}:
{
  flake.modules.nixos.flaresolverr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.flaresolverr-images
        self.modules.nixos.flaresolverr-deployment
        self.modules.nixos.flaresolverr-services
      ];

      options.media-server.flaresolverr = {
        enable = lib.mkEnableOption "Flaresolverr deployment on k3s";
      };
    };
}
