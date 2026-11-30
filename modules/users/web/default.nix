{
  self,
  ...
}:
{
  flake.modules.homeManager.web =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.firefox
        self.modules.homeManager.chrome
        self.modules.homeManager.brave
        self.modules.homeManager.thunderbird
        self.modules.homeManager.qbittorrent
      ];

      config = {
        firefox.enable = lib.mkDefault true;
        chrome.enable = lib.mkDefault true;
        brave.enable = lib.mkDefault true;
        thunderbird.enable = lib.mkDefault true;
        qbittorrent.enable = lib.mkDefault true;
      };
    };
}
