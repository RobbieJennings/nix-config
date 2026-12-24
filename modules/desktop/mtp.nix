{
  flake.modules.nixos.mtp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options = {
        mtp.enable = lib.mkEnableOption "MTP file transfer protocol";
      };

      config = lib.mkIf config.mtp.enable {
        services.gvfs.enable = true;
        environment.systemPackages = [ pkgs.libmtp ];
        services.udev.packages = [ pkgs.libmtp ];
      };
    };
}
