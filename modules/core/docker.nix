{
  flake.modules.nixos.docker =
    {
      config,
      lib,
      ...
    }:
    {
      options = {
        docker.enable = lib.mkEnableOption "docker";
      };

      config = lib.mkIf config.docker.enable {
        virtualisation.docker.enable = true;
      };
    };
}
