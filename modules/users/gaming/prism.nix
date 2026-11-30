{
  flake.modules.homeManager.prism =
    {
      lib,
      config,
      ...
    }:
    {
      options = {
        prism.enable = lib.mkEnableOption "prism minecraft launcher";
      };

      config = lib.mkIf config.prism.enable {
        services.flatpak.packages = [
          {
            appId = "org.prismlauncher.PrismLauncher";
            origin = "flathub";
          }
        ];
      };
    };
}
