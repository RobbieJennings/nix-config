{
  flake.modules.nixos.linkwarden-namespace =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.linkwarden.enable {
        services.k3s.manifests.linkwarden.content = [
          {
            apiVersion = "v1";
            kind = "Namespace";
            metadata = {
              name = "linkwarden";
            };
          }
        ];
      };
    };
}
