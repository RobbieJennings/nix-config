{
  flake.modules.nixos.netbird =
    {
      config,
      lib,
      ...
    }:
    {
      options = {
        netbird.enable = lib.mkEnableOption "netbird client daemon";
        secrets.netbird.enable = lib.mkEnableOption "netbird setup key";
      };

      config = lib.mkMerge [
        (lib.mkIf config.netbird.enable {
          services.resolved.enable = true;
          services.netbird.enable = true;
        })

        (lib.mkIf (config.netbird.enable && config.secrets.enable && config.secrets.netbird.enable) {
          sops.secrets."netbird/setup-key" = { };
          services.netbird.clients.default.login = {
            enable = true;
            setupKeyFile = config.sops.secrets."netbird/setup-key".path;
          };
        })
      ];
    };
}
