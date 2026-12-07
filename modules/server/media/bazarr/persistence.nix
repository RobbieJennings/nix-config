{
  flake.modules.nixos.bazarr-persistence =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.bazarr = {
        bazarrVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "5Gi";
          description = "Volume size for Bazarr";
        };
      };

      config = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
        services.k3s.manifests.bazarr.content = [
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata = {
              name = "bazarr-pv";
            };
            spec = {
              capacity.storage = config.media-server.bazarr.bazarrVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "bazarr";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "media";
                name = "bazarr-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "bazarr-pvc";
              namespace = "media";
            };
            spec = {
              resources.requests.storage = config.media-server.bazarr.bazarrVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "bazarr-pv";
            };
          }
        ];
      };
    };
}
