{
  self,
  ...
}:
{
  flake.modules.homeManager.editing =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.vuescan
        self.modules.homeManager.darktable
        self.modules.homeManager.krita
        self.modules.homeManager.gimp
        self.modules.homeManager.kdenlive
        self.modules.homeManager.audacity
      ];

      config = {
        vuescan.enable = lib.mkDefault true;
        darktable.enable = lib.mkDefault true;
        krita.enable = lib.mkDefault true;
        gimp.enable = lib.mkDefault true;
        kdenlive.enable = lib.mkDefault true;
        audacity.enable = lib.mkDefault true;
      };
    };
}
