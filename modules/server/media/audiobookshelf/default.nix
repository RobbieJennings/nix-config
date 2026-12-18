{
  self,
  ...
}:
{
  flake.modules.nixos.audiobookshelf =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.audiobookshelf-images
        self.modules.nixos.audiobookshelf-persistence
        self.modules.nixos.audiobookshelf-deployment
        self.modules.nixos.audiobookshelf-services
        self.modules.nixos.audiobookshelf-ingress
      ];

      options.media-server.audiobookshelf = {
        enable = lib.mkEnableOption "Audiobookshelf deployment on k3s";
      };
    };
}
