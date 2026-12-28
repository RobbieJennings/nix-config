{
  self,
  ...
}:
{
  flake.modules.nixos.linkwarden-meilisearch =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        meilisearchResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appSmall;
          description = "Resource profile for Linkwarden's Meilisearch instance";
        };
      };

      config = lib.mkIf config.linkwarden.enable {
        services.k3s.manifests.linkwarden.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "linkwarden-meilisearch";
              namespace = "linkwarden";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "linkwarden-meilisearch";
              template = {
                metadata.labels.app = "linkwarden-meilisearch";
                spec = {
                  containers = [
                    {
                      name = "meilisearch";
                      image = "${config._module.args.linkwardenImages.meilisearchImage.imageName}:${config._module.args.linkwardenImages.meilisearchImage.imageTag}";
                      ports = [ { containerPort = 7700; } ];
                      env = [
                        {
                          name = "MEILI_MASTER_KEY";
                          valueFrom.secretKeyRef = {
                            name = "linkwarden-secrets";
                            key = "MEILI_MASTER_KEY";
                          };
                        }
                        {
                          name = "MEILI_ENV";
                          value = "production";
                        }
                        {
                          name = "MEILI_DB_PATH";
                          value = "/meili_data/data.ms";
                        }
                      ];
                      startupProbe = {
                        httpGet = {
                          path = "/health";
                          port = 7700;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      readinessProbe = {
                        httpGet = {
                          path = "/health";
                          port = 7700;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      livenessProbe = {
                        httpGet = {
                          path = "/health";
                          port = 7700;
                        };
                        initialDelaySeconds = 30;
                        periodSeconds = 20;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      resources = config.linkwarden.meilisearchResources;
                      volumeMounts = [
                        {
                          name = "data";
                          mountPath = "/meili_data";
                        }
                      ];
                    }
                  ];
                  volumes = [
                    {
                      name = "data";
                      persistentVolumeClaim.claimName = "linkwarden-meili-pvc";
                    }
                  ];
                };
              };
            };
          }
        ];
      };
    };
}
