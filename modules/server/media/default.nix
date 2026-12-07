{
  self,
  ...
}:
{
  flake.modules.nixos.media-server =
    {
      config,
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.media-namespace
        self.modules.nixos.media-persistence
        self.modules.nixos.media-secrets
        self.modules.nixos.jellyfin
        self.modules.nixos.transmission
        self.modules.nixos.flaresolverr
        self.modules.nixos.prowlarr
        self.modules.nixos.radarr
        self.modules.nixos.sonarr
        self.modules.nixos.lidarr
        self.modules.nixos.seerr
        self.modules.nixos.bazarr
        self.modules.nixos.calibre-web-automated
        self.modules.nixos.audiobookshelf
        self.modules.nixos.shelfmark
      ];

      options.media-server = {
        enable = lib.mkEnableOption "jellyfin, transmission and servarr services on k3s";
      };

      config = lib.mkIf config.media-server.enable {
        media-server = {
          jellyfin.enable = lib.mkDefault true;
          transmission.enable = lib.mkDefault true;
          flaresolverr.enable = lib.mkDefault true;
          prowlarr.enable = lib.mkDefault true;
          radarr.enable = lib.mkDefault true;
          sonarr.enable = lib.mkDefault true;
          lidarr.enable = lib.mkDefault true;
          seerr.enable = lib.mkDefault true;
          bazarr.enable = lib.mkDefault true;
          calibre-web-automated.enable = lib.mkDefault true;
          audiobookshelf.enable = lib.mkDefault true;
          shelfmark.enable = lib.mkDefault true;
        };
      };
    };
}
