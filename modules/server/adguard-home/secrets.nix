{
  flake.modules.nixos.adguard-home-secrets =
    {
      config,
      lib,
      ...
    }:
    {
      options.secrets.adguard-home = {
        enable = lib.mkEnableOption "AdGuard Home login secrets";
      };

      config =
        lib.mkIf (config.adguard-home.enable && config.secrets.enable && config.secrets.adguard-home.enable)
          {
            sops.secrets = {
              "adguard-home/username" = { };
              "adguard-home/password" = { };
            };
          };
    };
}
