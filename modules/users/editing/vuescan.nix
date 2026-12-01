{
  self,
  ...
}:
{
  flake.modules.homeManager.vuescan =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options = {
        vuescan.enable = lib.mkEnableOption "vuescan scanning app";
        secrets.vuescan.enable = lib.mkEnableOption "vuescan license secrets";
      };

      config = lib.mkMerge [
        (lib.mkIf config.vuescan.enable {
          home.packages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.vuescan
          ];
        })

        (lib.mkIf (config.vuescan.enable && config.secrets.enable && config.secrets.vuescan.enable) {
          sops = {
            secrets = {
              "vuescan/user_id" = { };
              "vuescan/email_address" = { };
              "vuescan/customer_number" = { };
              "vuescan/serial_number" = { };
            };
            templates.".vuescanrc" = {
              path = "${config.home.homeDirectory}/.vuescanrc";
              content = ''
                UserID=${config.sops.placeholder."vuescan/user_id"}
                SerialNumber=${config.sops.placeholder."vuescan/serial_number"}
                CustomerNumber=${config.sops.placeholder."vuescan/customer_number"}
                EmailAddress=${config.sops.placeholder."vuescan/email_address"}
              '';
            };
          };
        })
      ];
    };
}
