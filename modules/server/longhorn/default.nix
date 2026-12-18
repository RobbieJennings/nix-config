{
  self,
  ...
}:
{
  flake.modules.nixos.longhorn =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        self.modules.nixos.longhorn-charts
        self.modules.nixos.longhorn-images
        self.modules.nixos.longhorn-settings
        self.modules.nixos.longhorn-services
        self.modules.nixos.longhorn-ingress
        self.modules.nixos.longhorn-secrets
        self.modules.nixos.longhorn-backup-job
        self.modules.nixos.longhorn-trim-job
      ];

      options.longhorn = {
        enable = lib.mkEnableOption "longhorn helm chart on k3s";
      };

      config = lib.mkIf config.longhorn.enable {
        systemd.tmpfiles.rules = [
          "L+ /usr/local/bin - - - - /run/current-system/sw/bin/"
        ];
        environment.systemPackages = [
          pkgs.util-linux
          pkgs.nfs-utils
        ];
        services.openiscsi = {
          enable = true;
          name = "${config.networking.hostName}-initiatorhost";
        };
      };
    };
}
