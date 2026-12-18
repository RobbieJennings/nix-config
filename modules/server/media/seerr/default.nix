{
  self,
  ...
}:
{
  flake.modules.nixos.seerr =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.seerr-images
        self.modules.nixos.seerr-persistence
        self.modules.nixos.seerr-deployment
        self.modules.nixos.seerr-services
        self.modules.nixos.seerr-ingress
      ];

      options.media-server.seerr = {
        enable = lib.mkEnableOption "Seerr deployment on k3s";
      };
    };
}
