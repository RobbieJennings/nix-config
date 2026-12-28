{
  self,
  ...
}:
{
  flake.modules.nixos.linkwarden-deployment =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appSmall;
          description = "Resource profile for Linkwarden";
        };
        signupsAllowed = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Allow new user registrations";
        };
      };

      config = lib.mkIf config.linkwarden.enable {
        services.k3s.manifests.linkwarden.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "linkwarden";
              namespace = "linkwarden";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "linkwarden";
              template = {
                metadata.labels.app = "linkwarden";
                spec = {
                  containers = [
                    {
                      name = "linkwarden";
                      image = "${config._module.args.linkwardenImages.linkwardenImage.imageName}:${config._module.args.linkwardenImages.linkwardenImage.imageTag}";
                      ports = [ { containerPort = 3000; } ];
                      env = [
                        {
                          name = "AUTH_URL";
                          value = "https://${config.linkwarden.host}";
                        }
                        {
                          name = "AUTH_SECRET";
                          valueFrom.secretKeyRef = {
                            name = "linkwarden-secrets";
                            key = "AUTH_SECRET";
                          };
                        }
                        {
                          name = "DATABASE_URL";
                          valueFrom.secretKeyRef = {
                            name = "linkwarden-secrets";
                            key = "DATABASE_URL";
                          };
                        }
                        {
                          name = "MEILI_HOST";
                          value = "http://linkwarden-meilisearch.linkwarden.svc.cluster.local";
                        }
                        {
                          name = "MEILI_MASTER_KEY";
                          valueFrom.secretKeyRef = {
                            name = "linkwarden-secrets";
                            key = "MEILI_MASTER_KEY";
                          };
                        }
                        {
                          name = "NEXT_PUBLIC_DISABLE_REGISTRATION";
                          value = if config.linkwarden.signupsAllowed then "false" else "true";
                        }
                        {
                          name = "STORAGE_FOLDER";
                          value = "/data/data";
                        }
                        {
                          name = "TZ";
                          value = "UTC";
                        }
                      ];
                      startupProbe = {
                        httpGet = {
                          path = "/";
                          port = 3000;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      readinessProbe = {
                        httpGet = {
                          path = "/";
                          port = 3000;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      livenessProbe = {
                        httpGet = {
                          path = "/";
                          port = 3000;
                        };
                        initialDelaySeconds = 30;
                        periodSeconds = 20;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      resources = config.linkwarden.resources;
                      volumeMounts = [
                        {
                          name = "data";
                          mountPath = "/data/data";
                        }
                      ];
                    }
                  ];
                  volumes = [
                    {
                      name = "data";
                      persistentVolumeClaim.claimName = "linkwarden-pvc";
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
