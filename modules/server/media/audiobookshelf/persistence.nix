{
  flake.modules.nixos.audiobookshelf-persistence =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.audiobookshelf = {
        audiobookshelfVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "5Gi";
          description = "Volume size for Audiobookshelf";
        };
      };

      config = lib.mkIf (config.media-server.enable && config.media-server.audiobookshelf.enable) {
        services.k3s.manifests.audiobookshelf.content = [
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata = {
              name = "audiobookshelf-pv";
            };
            spec = {
              capacity.storage = config.media-server.audiobookshelf.audiobookshelfVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "audiobookshelf";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "media";
                name = "audiobookshelf-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "audiobookshelf-pvc";
              namespace = "media";
            };
            spec = {
              resources.requests.storage = config.media-server.audiobookshelf.audiobookshelfVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "audiobookshelf-pv";
            };
          }
        ];
      };
    };
}
