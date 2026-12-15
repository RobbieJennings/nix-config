{
  flake.modules.nixos.garage-secrets =
    {
      config,
      lib,
      ...
    }:
    {
      options.secrets.garage = {
        enable = lib.mkEnableOption "garage secrets";
      };

      config = lib.mkIf (config.garage.enable && config.secrets.enable && config.secrets.garage.enable) {
        sops = {
          secrets = {
            "garage/admin_api_key" = { };
          };
          templates = {
            garage-secrets = {
              content = builtins.toJSON {
                apiVersion = "v1";
                kind = "Secret";
                metadata = {
                  name = "garage-secrets";
                  namespace = "garage";
                };
                type = "Opaque";
                stringData = {
                  ADMIN_API_KEY = config.sops.placeholder."garage/admin_api_key";
                };
              };
              path = "/var/lib/rancher/k3s/server/manifests/garage-secrets.json";
            };
          };
        };
      };
    };
}
