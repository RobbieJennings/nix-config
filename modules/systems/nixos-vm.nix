{
  self,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.nixos-vm = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.modules.nixos.vm
      self.modules.nixos.core
      self.modules.nixos.desktop
      { impermanence.enable = true; }
      {
        imports = [
          (self.factory.desktop-user {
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
