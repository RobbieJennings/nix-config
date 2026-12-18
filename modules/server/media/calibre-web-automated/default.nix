{
  self,
  ...
}:
{
  flake.modules.nixos.calibre-web-automated =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.calibre-web-automated-images
        self.modules.nixos.calibre-web-automated-persistence
        self.modules.nixos.calibre-web-automated-deployment
        self.modules.nixos.calibre-web-automated-services
        self.modules.nixos.calibre-web-automated-ingress
      ];

      options.media-server.calibre-web-automated = {
        enable = lib.mkEnableOption "Calibre-Web-Automated deployment on k3s";
      };
    };
}
