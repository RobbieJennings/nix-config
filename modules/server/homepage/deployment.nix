{
  self,
  ...
}:
{
  flake.modules.nixos.homepage-deployment =
    {
      config,
      lib,
      ...
    }:
    {
      options.homepage = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.appMini;
          description = "Resource profile for Homepage";
        };
      };
      config = lib.mkIf config.homepage.enable {
        services.k3s.manifests.homepage.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "homepage";
              namespace = "homepage";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "homepage";
              template = {
                metadata.labels.app = "homepage";
                spec = {
                  containers = [
                    {
                      name = "homepage";
                      image = "${config._module.args.homepageImages.homepageImage.imageName}:${config._module.args.homepageImages.homepageImage.imageTag}";
                      ports = [
                        { containerPort = 3000; }
                      ];
                      env = [
                        {
                          name = "HOMEPAGE_ALLOWED_HOSTS";
                          value = "*";
                        }
                        {
                          name = "HOMEPAGE_VAR_GRAFANA_USERNAME";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "GRAFANA_USERNAME";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_GRAFANA_PASSWORD";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "GRAFANA_PASSWORD";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_NEXTCLOUD_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "NEXTCLOUD_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_FORGEJO_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "FORGEJO_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_IMMICH_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "IMMICH_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_FRESHRSS_USERNAME";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "FRESHRSS_USERNAME";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_FRESHRSS_PASSWORD";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "FRESHRSS_PASSWORD";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_ADGUARD_HOME_USERNAME";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "ADGUARD_HOME_USERNAME";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_ADGUARD_HOME_PASSWORD";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "ADGUARD_HOME_PASSWORD";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_LINKWARDEN_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "LINKWARDEN_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_JELLYFIN_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "JELLYFIN_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_CALIBRE_USERNAME";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "CALIBRE_USERNAME";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_CALIBRE_PASSWORD";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "CALIBRE_PASSWORD";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_AUDIOBOOKSHELF_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "AUDIOBOOKSHELF_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_PROWLARR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "PROWLARR_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_RADARR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "RADARR_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_SONARR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "SONARR_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_LIDARR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "LIDARR_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_BAZARR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "BAZARR_KEY";
                            optional = true;
                          };
                        }
                        {
                          name = "HOMEPAGE_VAR_SEERR_KEY";
                          valueFrom.secretKeyRef = {
                            name = "homepage-secrets";
                            key = "SEERR_KEY";
                            optional = true;
                          };
                        }
                      ];
                      volumeMounts = [
                        {
                          name = "settings";
                          mountPath = "/app/config/settings.yaml";
                          subPath = "settings.yaml";
                        }
                        {
                          name = "widgets";
                          mountPath = "/app/config/widgets.yaml";
                          subPath = "widgets.yaml";
                        }
                        {
                          name = "services";
                          mountPath = "/app/config/services.yaml";
                          subPath = "services.yaml";
                        }
                        {
                          name = "bookmarks";
                          mountPath = "/app/config/bookmarks.yaml";
                          subPath = "bookmarks.yaml";
                        }
                        {
                          name = "storage";
                          mountPath = "/storage";
                          readOnly = true;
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
                        initialDelaySeconds = 15;
                        periodSeconds = 10;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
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
                      resources = config.homepage.resources;
                    }
                  ];
                  volumes = [
                    {
                      name = "settings";
                      configMap.name = "homepage-settings";
                    }
                    {
                      name = "widgets";
                      configMap.name = "homepage-widgets";
                    }
                    {
                      name = "services";
                      configMap.name = "homepage-services";
                    }
                    {
                      name = "bookmarks";
                      configMap.name = "homepage-bookmarks";
                    }
                    {
                      name = "storage";
                      hostPath = {
                        path = "/storage";
                        type = "Directory";
                      };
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
