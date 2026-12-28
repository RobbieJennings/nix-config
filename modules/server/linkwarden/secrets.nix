{
  flake.modules.nixos.linkwarden-secrets =
    {
      config,
      lib,
      ...
    }:
    {
      options.secrets.linkwarden = {
        enable = lib.mkEnableOption "Linkwarden secrets";
      };

      config =
        lib.mkIf (config.linkwarden.enable && config.secrets.enable && config.secrets.linkwarden.enable)
          {
            sops = {
              secrets = {
                "linkwarden/auth_secret" = { };
                "linkwarden/meilisearch_key" = { };
                "linkwarden/postgres_password" = { };
                "linkwarden/aws_access_key" = { };
                "linkwarden/aws_secret_key" = { };
                "linkwarden/key" = { };
              };
              templates = {
                linkwarden-secrets = {
                  content = builtins.toJSON {
                    apiVersion = "v1";
                    kind = "Secret";
                    metadata = {
                      name = "linkwarden-secrets";
                      namespace = "linkwarden";
                    };
                    type = "Opaque";
                    stringData = {
                      username = "linkwarden";
                      password = config.sops.placeholder."linkwarden/postgres_password";
                      DATABASE_URL = "postgresql://linkwarden:${
                        config.sops.placeholder."linkwarden/postgres_password"
                      }@linkwarden-postgres-rw:5432/linkwarden";
                      AUTH_SECRET = config.sops.placeholder."linkwarden/auth_secret";
                      MEILI_MASTER_KEY = config.sops.placeholder."linkwarden/meilisearch_key";
                      AWS_ACCESS_KEY_ID = config.sops.placeholder."linkwarden/aws_access_key";
                      AWS_SECRET_ACCESS_KEY = config.sops.placeholder."linkwarden/aws_secret_key";
                      AWS_REGION = "garage";
                    };
                  };
                  path = "/var/lib/rancher/k3s/server/manifests/linkwarden-secrets.json";
                };
              };
            };
          };
    };
}
