{
  self,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.optiplex3070 = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.modules.nixos.optiplex3070
      self.modules.nixos.core
      self.modules.nixos.server
      {
        impermanence.enable = true;
        secrets = {
          enable = true;
          passwords.enable = true;
          authorizedKeys.enable = true;
          netbird.enable = true;
          k3s.enable = true;
          cert-manager.enable = true;
          adguard-home.enable = true;
          vaultwarden.enable = true;
          linkwarden.enable = true;
          homepage.enable = true;
          longhorn.enable = true;
          garage.enable = true;
          grafana.enable = true;
          prometheus.enable = true;
          loki.enable = true;
          forgejo.enable = true;
          nextcloud.enable = true;
          immich.enable = true;
          freshrss.enable = true;
          media-server.enable = true;
          netbird-operator.enable = true;
        };
      }
      {
        imports = [
          (self.factory.server-user {
            username = "robbie";
            isAdmin = true;
          })
        ];
        home-manager.users.robbie = {
          programs.git = {
            enable = true;
            settings.user = {
              name = "robbiejennings";
              email = "robbie.jennings97@gmail.com";
            };
          };
        };
      }
    ];
  };
}
