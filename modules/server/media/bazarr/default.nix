{
  self,
  ...
}:
{
  flake.modules.nixos.bazarr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.bazarr-images
        self.modules.nixos.bazarr-persistence
        self.modules.nixos.bazarr-deployment
        self.modules.nixos.bazarr-services
        self.modules.nixos.bazarr-ingress
      ];

      options.media-server.bazarr = {
        enable = lib.mkEnableOption "Bazarr deployment on k3s";
      };
    };
}
