{
  flake.modules.nixos.vaultwarden-namespace =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.vaultwarden.enable {
        services.k3s.manifests.vaultwarden.content = [
          {
            apiVersion = "v1";
            kind = "Namespace";
            metadata = {
              name = "vaultwarden";
            };
          }
        ];
      };
    };
}
