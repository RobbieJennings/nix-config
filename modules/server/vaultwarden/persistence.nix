{
  flake.modules.nixos.vaultwarden-persistence =
    {
      config,
      lib,
      ...
    }:
    {
      options.vaultwarden = {
        vaultwardenVolumeSize = lib.mkOption {
          type = lib.types.str;
          default = "5Gi";
          description = "Volume size for Vaultwarden";
        };
      };

      config = lib.mkIf config.vaultwarden.enable {
        services.k3s.manifests.vaultwarden.content = [
          {
            apiVersion = "v1";
            kind = "PersistentVolume";
            metadata = {
              name = "vaultwarden-pv";
            };
            spec = {
              capacity.storage = config.vaultwarden.vaultwardenVolumeSize;
              volumeMode = "Filesystem";
              accessModes = [ "ReadWriteOnce" ];
              persistentVolumeReclaimPolicy = "Retain";
              csi = {
                driver = "driver.longhorn.io";
                volumeHandle = "vaultwarden";
                fsType = "ext4";
              };
              claimRef = {
                namespace = "vaultwarden";
                name = "vaultwarden-pvc";
              };
            };
          }
          {
            apiVersion = "v1";
            kind = "PersistentVolumeClaim";
            metadata = {
              name = "vaultwarden-pvc";
              namespace = "vaultwarden";
            };
            spec = {
              resources.requests.storage = config.vaultwarden.vaultwardenVolumeSize;
              accessModes = [ "ReadWriteOnce" ];
              volumeName = "vaultwarden-pv";
            };
          }
        ];
      };
    };
}
