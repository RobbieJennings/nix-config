{
  flake.modules.homeManager.thunderbird =
    {
      lib,
      config,
      ...
    }:
    {
      options = {
        thunderbird.enable = lib.mkEnableOption "thunderbird email client";
      };

      config = lib.mkIf config.thunderbird.enable {
        services.flatpak.packages = [
          {
            appId = "org.mozilla.Thunderbird";
            origin = "flathub";
          }
        ];
      };
    };
}
