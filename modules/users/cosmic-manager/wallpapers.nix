{
  flake.modules.homeManager.cosmic-manager-wallpapers =
    {
      lib,
      cosmicLib,
      config,
      ...
    }:
    {
      options = {
        cosmic-manager.wallpapers.enable = lib.mkEnableOption "cosmic-manager wallpapers customisations";
      };

      config = lib.mkIf (config.theme.enable && config.cosmic-manager.wallpapers.enable) {
        wayland.desktopManager.cosmic.wallpapers = [
          {
            filter_by_theme = true;
            filter_method = cosmicLib.cosmic.mkRON "enum" "Lanczos";
            output = "all";
            rotation_frequency = 300;
            sampling_method = cosmicLib.cosmic.mkRON "enum" "Alphanumeric";
            scaling_mode = cosmicLib.cosmic.mkRON "enum" "Zoom";
            source = cosmicLib.cosmic.mkRON "enum" {
              value = [ "${config.stylix.image}" ];
              variant = "Path";
            };
          }
        ];
      };
    };
}
