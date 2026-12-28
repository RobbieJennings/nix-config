{
  flake.modules.nixos.linkwarden-persistence =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        linkwardenVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "10Gi";
          description = "Volume size for Linkwarden application data";
        };
        meilisearchVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "5Gi";
          description = "Volume size for Linkwarden Meilisearch data";
        };
        postgresVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "8Gi";
          description = "Volume size for Linkwarden PostgreSQL database";
        };
      };

      config = lib.mkIf config.linkwarden.enable {
        services.k3s.manifests.linkwarden.content = [
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata.name = "linkwarden-pv";
            spec = {
              capacity.storage = config.linkwarden.linkwardenVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "linkwarden";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "linkwarden";
                name = "linkwarden-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "linkwarden-pvc";
              namespace = "linkwarden";
            };
            spec = {
              resources.requests.storage = config.linkwarden.linkwardenVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "linkwarden-pv";
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata.name = "linkwarden-meili-pv";
            spec = {
              capacity.storage = config.linkwarden.meilisearchVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "linkwarden-meili";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "linkwarden";
                name = "linkwarden-meili-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "linkwarden-meili-pvc";
              namespace = "linkwarden";
            };
            spec = {
              resources.requests.storage = config.linkwarden.meilisearchVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "linkwarden-meili-pv";
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata.name = "linkwarden-pg-pv";
            spec = {
              capacity.storage = config.linkwarden.postgresVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "linkwarden-pg";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "linkwarden";
                name = "linkwarden-postgres-1";
              };
            };
          }
        ];
      };
    };
}
