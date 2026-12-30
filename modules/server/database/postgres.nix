{
  self,
  ...
}:
{
  flake.modules.nixos.postgres =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cnpgChart = {
        name = "cloudnative-pg";
        repo = "https://cloudnative-pg.github.io/charts";
        version = "0.30.0";
        hash = "sha256-mT2oMfbvjdOLjSLaiKTCH8TVpSDAKhzu5M3k9ZPnfDw=";
      };
      barmanPluginChart = {
        name = "plugin-barman-cloud";
        repo = "https://cloudnative-pg.github.io/charts";
        version = "0.9.0";
        hash = "sha256-f7eOifJcGHN+VkmuPF6EAGUFL4l1fVQerzEKFwbr190=";
      };
      postgresImages = {
        operatorImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/cloudnative-pg/cloudnative-pg";
          imageDigest = "sha256:6ed63fb1eabc68487e1abdc5ca70973ccb8caced885f887a8953f0260ca9293e";
          hash = "sha256-BJrIwnGyzTcFEAnz6c4P/GfegqGuAUiuX2F7MC3iGlU=";
          finalImageTag = "1.31.0";
          arch = "amd64";
        };
        barmanPluginImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/cloudnative-pg/plugin-barman-cloud";
          imageDigest = "sha256:6404a416718bd7aad943c67a25a7bb20d0558b43edfeab0bf167f013ca435882";
          hash = "sha256-vvNHKKomVGd+W5wSIPBY3omMAJXv2F7ZcJJcR3MDY6o=";
          finalImageTag = "v0.16.0";
          arch = "amd64";
        };
        postgresImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/cloudnative-pg/postgresql";
          imageDigest = "sha256:d4d779d419b39affea1877ef054e387c2738eef11e22d87ef8f0658b9fa48cf0";
          hash = "sha256-2FJfCyExfdXSQZJJg6QpBRNdEJ2lOfOjt7/iSQTjvkE=";
          finalImageTag = "19.0-standard-trixie";
          arch = "amd64";
        };
        pgvectorImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/cloudnative-pg/pgvector";
          imageDigest = "sha256:ecbda7ca906eb1901d5db0cf6bfdd8029a6ff1b2a5179a1a81e514a6333ba7c7";
          hash = "sha256-T87ZLel93DwofYe3yWxVBxhm3HCdFap3GzypDbN/MQ8=";
          finalImageTag = "1.0.0-19-trixie";
          arch = "amd64";
        };
        vchordImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/pgsty/cnpg/vchord";
          imageDigest = "sha256:b153163e0c6d131f946849c9fb18b4e40bd5da375d83585a0bcc45af84c0893f";
          hash = "sha256-BWbk07gufOHWnSoP56btJlSM3/lJSYjvxVZ4RaUmG/o=";
          finalImageTag = "1.5.0-19";
          arch = "amd64";
        };
      };
    in
    {
      options.postgres = {
        enable = lib.mkEnableOption "Cloudnative-pg helm chart on k3s";
        operatorResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for CNPG operator";
        };
        barmanPluginResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for CNPG Barman plugin";
        };
      };

      config = {
        _module.args.postgresImages = postgresImages;
        services.k3s = lib.mkIf config.postgres.enable {
          images = builtins.attrValues postgresImages;
          autoDeployCharts = {
            cloudnative-pg = cnpgChart // {
              targetNamespace = "cnpg-system";
              createNamespace = true;
              values = {
                image = {
                  repository = postgresImages.operatorImage.imageName;
                  tag = postgresImages.operatorImage.imageTag;
                };
                resources = config.postgres.operatorResources;
              };
              extraDeploy = [
                {
                  apiVersion = "postgresql.cnpg.io/v1";
                  kind = "ClusterImageCatalog";
                  metadata = {
                    name = "postgresql-global";
                  };
                  spec = {
                    images = [
                      {
                        major = 19;
                        image = "${postgresImages.postgresImage.imageName}:${postgresImages.postgresImage.imageTag}";
                        extensions = [
                          {
                            name = "pgvector";
                            image.reference = "${postgresImages.pgvectorImage.imageName}:${postgresImages.pgvectorImage.imageTag}";
                          }
                          {
                            name = "vchord";
                            image.reference = "${postgresImages.vchordImage.imageName}:${postgresImages.vchordImage.imageTag}";
                          }
                        ];
                      }
                    ];
                  };
                }
              ];
            };
            barman-plugin = barmanPluginChart // {
              targetNamespace = "cnpg-system";
              createNamespace = true;
              values = {
                image = {
                  repository = postgresImages.barmanPluginImage.imageName;
                  tag = postgresImages.barmanPluginImage.imageTag;
                };
                resources = config.postgres.barmanPluginResources;
              };
            };
          };
        };
      };
    };
}
