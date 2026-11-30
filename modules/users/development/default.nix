{
  self,
  ...
}:
{
  flake.modules.homeManager.development =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.vscode
        self.modules.homeManager.cursor
        self.modules.homeManager.neovim
        self.modules.homeManager.oh-my-posh
      ];

      config = {
        vscode.enable = lib.mkDefault true;
        cursor.enable = lib.mkDefault true;
        neovim.enable = lib.mkDefault true;
        oh-my-posh.enable = lib.mkDefault true;
      };
    };
}
