{
  flake.modules.nixos.vaultwarden-secrets =
    {
      config,
      lib,
      ...
    }:
    {
      options.secrets.vaultwarden = {
        enable = lib.mkEnableOption "vaultwarden secrets";
      };

      config =
        lib.mkIf (config.vaultwarden.enable && config.secrets.enable && config.secrets.vaultwarden.enable)
          {
            sops = {
              secrets = {
                "vaultwarden/admin_token" = { };
              };
              templates = {
                vaultwarden-secrets = {
                  content = builtins.toJSON {
                    apiVersion = "v1";
                    kind = "Secret";
                    metadata = {
                      name = "vaultwarden-secrets";
                      namespace = "vaultwarden";
                    };
                    type = "Opaque";
                    stringData = {
                      ADMIN_TOKEN = config.sops.placeholder."vaultwarden/admin_token";
                    };
                  };
                  path = "/var/lib/rancher/k3s/server/manifests/vaultwarden-secrets.json";
                };
              };
            };
          };
    };
}
