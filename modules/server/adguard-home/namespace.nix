{
  flake.modules.nixos.adguard-home-namespace =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.adguard-home.enable {
        services.k3s.manifests.adguard-home.content = [
          {
            apiVersion = "v1";
            kind = "Namespace";
            metadata = {
              name = "adguard-home";
            };
          }
        ];
      };
    };
}
