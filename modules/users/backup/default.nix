{
  self,
  ...
}:
{
  flake.modules.homeManager.backup =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.homeManager.restic
      ];

      config = {
        restic.enable = lib.mkDefault true;
      };
    };
}
