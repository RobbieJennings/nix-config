{
  self,
  ...
}:
{
  flake.modules.homeManager.utilities =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.vlc
        self.modules.homeManager.office
        self.modules.homeManager.spotify
        self.modules.homeManager.calibre
        self.modules.homeManager.obsidian
        self.modules.homeManager.obs
        self.modules.homeManager.kolourpaint
      ];

      config = {
        vlc.enable = lib.mkDefault true;
        office.enable = lib.mkDefault true;
        spotify.enable = lib.mkDefault true;
        calibre.enable = lib.mkDefault true;
        obsidian.enable = lib.mkDefault true;
        obs.enable = lib.mkDefault true;
        kolourpaint.enable = lib.mkDefault true;
      };
    };
}
