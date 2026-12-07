{
  self,
  ...
}:
{
  flake.modules.nixos.bazarr-deployment =
    {
      config,
      lib,
      ...
    }:
    {
      options.media-server.bazarr = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appSmall;
          description = "Resource profile for Bazarr";
        };
      };

      config = lib.mkIf (config.media-server.enable && config.media-server.bazarr.enable) {
        services.k3s.manifests.bazarr.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "bazarr";
              namespace = "media";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "bazarr";
              template = {
                metadata.labels.app = "bazarr";
                spec = {
                  securityContext = {
                    fsGroup = 1000;
                    runAsUser = 1000;
                    runAsGroup = 1000;
                  };
                  containers = [
                    {
                      name = "bazarr";
                      image = "${config._module.args.bazarrImages.bazarrImage.imageName}:${config._module.args.bazarrImages.bazarrImage.imageTag}";
                      ports = [ { containerPort = 6767; } ];
                      env = [
                        {
                          name = "PUID";
                          value = "1000";
                        }
                        {
                          name = "PGID";
                          value = "1000";
                        }
                      ];
                      resources = config.media-server.bazarr.resources;
                      startupProbe = {
                        httpGet = {
                          path = "/";
                          port = 6767;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      readinessProbe = {
                        httpGet = {
                          path = "/";
                          port = 6767;
                        };
                        initialDelaySeconds = 15;
                        periodSeconds = 10;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      livenessProbe = {
                        httpGet = {
                          path = "/";
                          port = 6767;
                        };
                        initialDelaySeconds = 30;
                        periodSeconds = 20;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      volumeMounts = [
                        {
                          name = "config";
                          mountPath = "/config";
                        }
                        {
                          name = "media";
                          mountPath = "/media";
                        }
                      ];
                    }
                  ];
                  volumes = [
                    {
                      name = "config";
                      persistentVolumeClaim.claimName = "bazarr-pvc";
                    }
                    {
                      name = "media";
                      persistentVolumeClaim.claimName = "media-pvc";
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
