{
  flake.modules.nixos.adguard-home-persistence =
    {
      config,
      lib,
      ...
    }:
    {
      options.adguard-home = {
        adguardHomeVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "5Gi";
          description = "Volume size for AdGuard Home";
        };
      };

      config = lib.mkIf config.adguard-home.enable {
        services.k3s.manifests.adguard-home.content = [
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata = {
              name = "adguard-home-pv";
            };
            spec = {
              capacity.storage = config.adguard-home.adguardHomeVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "adguard-home";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "adguard-home";
                name = "adguard-home-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "adguard-home-pvc";
              namespace = "adguard-home";
            };
            spec = {
              resources.requests.storage = config.adguard-home.adguardHomeVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "adguard-home-pv";
            };
          }
        ];
      };
    };
}
