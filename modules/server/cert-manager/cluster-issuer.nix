{
  flake.modules.nixos.cert-manager-cluster-issuer =
    {
      config,
      lib,
      ...
    }:
    {
      options.cert-manager.cloudflare = {
        dnsZone = lib.mkOption {
          type = lib.types.str;
          default = "robbiejennings.com";
          description = "Cloudflare DNS zone used for ACME DNS-01 challenges";
        };
        email = lib.mkOption {
          type = lib.types.str;
          default = "robbie.jennings97@gmail.com";
          description = "Email address used for Let's Encrypt ACME account registration";
        };
      };

      config = lib.mkIf config.cert-manager.enable {
        services.k3s.autoDeployCharts.cert-manager.extraDeploy = [
          {
            apiVersion = "cert-manager.io/v1";
            kind = "ClusterIssuer";
            metadata.name = "letsencrypt-cloudflare";
            spec.acme = {
              email = config.cert-manager.cloudflare.email;
              server = "https://acme-v02.api.letsencrypt.org/directory";
              privateKeySecretRef.name = "letsencrypt-cloudflare-account-key";
              solvers = [
                {
                  dns01.cloudflare = {
                    apiTokenSecretRef = {
                      name = "cloudflare-secrets";
                      key = "api-token";
                    };
                  };
                  selector.dnsZones = [
                    config.cert-manager.cloudflare.dnsZone
                  ];
                }
              ];
            };
          }
        ];
      };
    };
}
