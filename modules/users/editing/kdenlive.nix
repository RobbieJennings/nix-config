{
  flake.modules.homeManager.kdenlive =
    {
      lib,
      config,
      ...
    }:
    {
      options = {
        kdenlive.enable = lib.mkEnableOption "kdenlive editing app";
      };

      config = lib.mkIf config.kdenlive.enable {
        services.flatpak.packages = [
          {
            appId = "org.kde.kdenlive";
            origin = "flathub";
          }
        ];
      };
    };
}
