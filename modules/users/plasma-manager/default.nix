{
  self,
  inputs,
  ...
}:
{
  flake.modules.homeManager.plasma-manager =
    {
      lib,
      config,
      ...
    }:
    {
      imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        self.modules.homeManager.plasma-manager-input
        self.modules.homeManager.plasma-manager-look-and-feel
        self.modules.homeManager.plasma-manager-panels
      ];

      options = {
        plasma-manager.enable = lib.mkEnableOption "plasma-manager";
      };

      config = lib.mkMerge [
        {
          plasma-manager.enable = lib.mkDefault true;
        }

        (lib.mkIf config.plasma-manager.enable {
          programs.plasma.enable = true;
          plasma-manager = {
            input.enable = lib.mkDefault true;
            look-and-feel.enable = lib.mkDefault true;
            panels.enable = lib.mkDefault true;
          };
        })
      ];
    };
}
