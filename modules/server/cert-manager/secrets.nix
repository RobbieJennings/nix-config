{
  flake.modules.nixos.cert-manager-secrets =
    {
      config,
      lib,
      ...
    }:
    {
      options.secrets.cert-manager = {
        enable = lib.mkEnableOption "cert-manager secrets";
      };

      config =
        lib.mkIf (config.cert-manager.enable && config.secrets.enable && config.secrets.cert-manager.enable)
          {
            sops = {
              secrets = {
                "cert-manager/cloudflare_api_token" = { };
              };
              templates = {
                cert-manager-secrets = {
                  content = builtins.toJSON {
                    apiVersion = "v1";
                    kind = "Secret";
                    metadata = {
                      name = "cloudflare-secrets";
                      namespace = "cert-manager";
                    };
                    type = "Opaque";
                    stringData = {
                      api-token = config.sops.placeholder."cert-manager/cloudflare_api_token";
                    };
                  };
                  path = "/var/lib/rancher/k3s/server/manifests/cert-manager-secrets.json";
                };
              };
            };
          };
    };
}
