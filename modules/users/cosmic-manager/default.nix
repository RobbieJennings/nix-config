{
  self,
  inputs,
  ...
}:
{
  flake.modules.homeManager.cosmic-manager =
    {
      lib,
      config,
      ...
    }:
    {
      options = {
        cosmic-manager.enable = lib.mkEnableOption "cosmic-manager";
      };

      imports = [
        inputs.cosmic-manager.homeManagerModules.cosmic-manager
        self.modules.homeManager.cosmic-manager-appearance
        self.modules.homeManager.cosmic-manager-applets
        self.modules.homeManager.cosmic-manager-compositor
        self.modules.homeManager.cosmic-manager-panels
        self.modules.homeManager.cosmic-manager-shortcuts
        self.modules.homeManager.cosmic-manager-wallpapers
      ];

      config = lib.mkMerge [
        {
          cosmic-manager.enable = lib.mkDefault true;
        }

        (lib.mkIf config.cosmic-manager.enable {
          wayland.desktopManager.cosmic.enable = true;
          cosmic-manager = {
            appearance.enable = lib.mkDefault true;
            applets.enable = lib.mkDefault true;
            compositor.enable = lib.mkDefault true;
            panels.enable = lib.mkDefault true;
            shortcuts.enable = lib.mkDefault true;
            wallpapers.enable = lib.mkDefault true;
          };
        })
      ];
    };
}
