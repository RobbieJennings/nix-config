{
  self,
  ...
}:
{
  flake.modules.homeManager.gaming =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.heroic
        self.modules.homeManager.lutris
        self.modules.homeManager.prism
      ];

      config = {
        heroic.enable = lib.mkDefault true;
        lutris.enable = lib.mkDefault true;
        prism.enable = lib.mkDefault true;
      };
    };
}
