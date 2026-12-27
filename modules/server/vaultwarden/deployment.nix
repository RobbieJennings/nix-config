{
  self,
  ...
}:
{
  flake.modules.nixos.vaultwarden-deployment =
    {
      config,
      lib,
      ...
    }:
    {
      options.vaultwarden = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appSmall;
          description = "Resource profile for Vaultwarden";
        };
        signupsAllowed = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Allow new user registrations";
        };
      };

      config = lib.mkIf config.vaultwarden.enable {
        services.k3s.manifests.vaultwarden.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "vaultwarden";
              namespace = "vaultwarden";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "vaultwarden";
              template = {
                metadata.labels.app = "vaultwarden";
                spec = {
                  containers = [
                    {
                      name = "vaultwarden";
                      image = "${config._module.args.vaultwardenImages.vaultwardenImage.imageName}:${config._module.args.vaultwardenImages.vaultwardenImage.imageTag}";
                      ports = [ { containerPort = 80; } ];
                      env = [
                        {
                          name = "DOMAIN";
                          value = "https://${config.vaultwarden.host}";
                        }
                        {
                          name = "SIGNUPS_ALLOWED";
                          value = if config.vaultwarden.signupsAllowed then "true" else "false";
                        }
                        {
                          name = "WEBSOCKET_ENABLED";
                          value = "true";
                        }
                        {
                          name = "TZ";
                          value = "UTC";
                        }
                        {
                          name = "ADMIN_TOKEN";
                          valueFrom.secretKeyRef = {
                            name = "vaultwarden-secrets";
                            key = "ADMIN_TOKEN";
                          };
                        }
                      ];
                      startupProbe = {
                        httpGet = {
                          path = "/alive";
                          port = 80;
                        };
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      readinessProbe = {
                        httpGet = {
                          path = "/alive";
                          port = 80;
                        };
                        initialDelaySeconds = 15;
                        periodSeconds = 10;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      livenessProbe = {
                        httpGet = {
                          path = "/alive";
                          port = 80;
                        };
                        initialDelaySeconds = 30;
                        periodSeconds = 20;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      resources = config.vaultwarden.resources;
                      volumeMounts = [
                        {
                          name = "data";
                          mountPath = "/data";
                        }
                      ];
                    }
                  ];
                  volumes = [
                    {
                      name = "data";
                      persistentVolumeClaim.claimName = "vaultwarden-pvc";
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
