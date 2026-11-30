{
  self,
  ...
}:
{
  flake.modules.nixos.core =
    {
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        self.modules.nixos.settings
        self.modules.nixos.auto-upgrade
        self.modules.nixos.garbage-collection
        self.modules.nixos.fwupd
        self.modules.nixos.bootloader
        self.modules.nixos.networking
        self.modules.nixos.ssh
        self.modules.nixos.netbird
        self.modules.nixos.docker
        self.modules.nixos.localisation
        self.modules.nixos.zsh
        self.modules.nixos.theme
        self.modules.nixos.impermanence
        self.modules.nixos.secrets
      ];

      config = {
        auto-upgrade.enable = lib.mkDefault true;
        garbage-collection.enable = lib.mkDefault true;
        fwupd.enable = lib.mkDefault true;
        bootloader.enable = lib.mkDefault true;
        ssh.enable = lib.mkDefault true;
        netbird.enable = lib.mkDefault true;
        networking.enable = lib.mkDefault true;
        docker.enable = lib.mkDefault true;
        localisation.enable = lib.mkDefault true;
        zsh.enable = lib.mkDefault true;
        theme.enable = lib.mkDefault true;

        environment.systemPackages = [
          pkgs.git
          pkgs.vim
          pkgs.wget
          pkgs.just
        ];

        home-manager.sharedModules = [
          {
            imports = [
              self.modules.homeManager.theme
              self.modules.homeManager.secrets
            ];

            theme.enable = lib.mkDefault true;
          }
        ];
      };
    };
}
