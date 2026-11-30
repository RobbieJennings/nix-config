{
  flake.modules.homeManager.obs =
    {
      lib,
      config,
      ...
    }:
    {
      options = {
        obs.enable = lib.mkEnableOption "obs studio screen recorder";
      };

      config = lib.mkIf config.obs.enable {
        programs.obs-studio = {
          enable = true;
          plugins = [ ];
        };
      };
    };
}
