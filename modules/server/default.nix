{
  self,
  ...
}:
{
  flake.modules.nixos.server =
    {
      config,
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.k3s
        self.modules.nixos.resource-profiles
        self.modules.nixos.metallb
        self.modules.nixos.longhorn
        self.modules.nixos.garage
        self.modules.nixos.postgres
        self.modules.nixos.valkey-operator
        self.modules.nixos.node-feature-discovery
        self.modules.nixos.cert-manager
        self.modules.nixos.adguard-home
        self.modules.nixos.vaultwarden
        self.modules.nixos.linkwarden
        self.modules.nixos.intel-device-plugins
        self.modules.nixos.monitoring
        self.modules.nixos.nextcloud
        self.modules.nixos.forgejo
        self.modules.nixos.immich
        self.modules.nixos.freshrss
        self.modules.nixos.homepage
        self.modules.nixos.blog
        self.modules.nixos.media-server
        self.modules.nixos.netbird-operator
      ];

      config = lib.mkMerge [
        {
          k3s.enable = lib.mkDefault true;
          metallb.enable = lib.mkDefault true;
          longhorn.enable = lib.mkDefault true;
          garage.enable = lib.mkDefault true;
          postgres.enable = lib.mkDefault true;
          valkey-operator.enable = lib.mkDefault true;
          node-feature-discovery.enable = lib.mkDefault true;
          cert-manager.enable = lib.mkDefault true;
          adguard-home.enable = lib.mkDefault true;
          vaultwarden.enable = lib.mkDefault true;
          linkwarden.enable = lib.mkDefault true;
          intel-device-plugins.enable = lib.mkDefault true;
          monitoring.enable = lib.mkDefault true;
          nextcloud.enable = lib.mkDefault true;
          forgejo.enable = lib.mkDefault true;
          immich.enable = lib.mkDefault true;
          freshrss.enable = lib.mkDefault true;
          homepage.enable = lib.mkDefault true;
          blog.enable = lib.mkDefault true;
          media-server.enable = lib.mkDefault true;
          netbird-operator.enable = lib.mkDefault true;
        }

        (lib.mkIf config.impermanence.enable {
          environment.persistence."/persist" = {
            hideMounts = true;
            directories = [
              "/var/log"
              "/var/lib/nixos"
              "/var/lib/systemd/coredump"
              "/var/lib/rancher/k3s"
              "/var/lib/longhorn"
              "/var/lib/netbird"
              "/etc/NetworkManager/system-connections"
              "/etc/nixos"
              "/etc/ssh"
              "/root/.ssh"
            ];
          };
        })
      ];
    };
}
