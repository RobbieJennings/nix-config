{
  flake.modules.nixos.homepage-homepage-services =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.homepage.enable {
        services.k3s.manifests.homepage.content = [
          {
            apiVersion = "v1";
            kind = "ConfigMap";
            metadata = {
              name = "homepage-services";
              namespace = "homepage";
            };
            data."services.yaml" = builtins.toJSON [
              {
                Services = [
                  {
                    Jellyfin = {
                      href = "http://${config.media-server.jellyfin.host}";
                      description = "Media Playback";
                      widgets = [
                        {
                          type = "jellyfin";
                          url = "http://jellyfin.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_JELLYFIN_KEY}}";
                          version = 2;
                          enableBlocks = true;
                          enableNowPlaying = true;
                          enableUser = true;
                          enableMediaControl = true;
                          showEpisodeNumber = true;
                          expandOneStreamToTwoRows = true;
                        }
                      ];
                    };
                  }
                  {
                    Calibre-Web = {
                      href = "http://${config.media-server.calibre-web-automated.host}";
                      description = "E-Book Library";
                      widgets = [
                        {
                          type = "calibreweb";
                          url = "http://calibre-web-automated.media.svc.cluster.local";
                          username = "{{HOMEPAGE_VAR_CALIBRE_USERNAME}}";
                          password = "{{HOMEPAGE_VAR_CALIBRE_PASSWORD}}";
                        }
                      ];
                    };
                  }
                  {
                    Audiobookshelf = {
                      href = "http://${config.media-server.audiobookshelf.host}";
                      description = "Audiobook Library";
                      widgets = [
                        {
                          type = "audiobookshelf";
                          url = "http://audiobookshelf.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_AUDIOBOOKSHELF_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Nextcloud = {
                      href = "http://${config.nextcloud.host}";
                      description = "Cloud Storage";
                      widgets = [
                        {
                          type = "nextcloud";
                          url = "http://nextcloud.nextcloud.svc.cluster.local";
                          username = "{{HOMEPAGE_VAR_NEXTCLOUD_USERNAME}}";
                          password = "{{HOMEPAGE_VAR_NEXTCLOUD_PASSWORD}}";
                        }
                      ];
                    };
                  }
                  {
                    Immich = {
                      href = "http://${config.immich.host}";
                      description = "Photo & Video Storage";
                      widgets = [
                        {
                          type = "immich";
                          url = "http://immich.immich.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_IMMICH_KEY}}";
                          version = 2;
                        }
                      ];
                    };
                  }
                  {
                    Forgejo = {
                      href = "http://${config.forgejo.host}";
                      description = "Git Server";
                      widgets = [
                        {
                          type = "gitea";
                          url = "http://forgejo.forgejo.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_FORGEJO_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    FreshRSS = {
                      href = "http://${config.freshrss.host}";
                      description = "RSS News Aggregator";
                      widgets = [
                        {
                          type = "freshrss";
                          url = "http://freshrss.freshrss.svc.cluster.local";
                          username = "{{HOMEPAGE_VAR_FRESHRSS_USERNAME}}";
                          password = "{{HOMEPAGE_VAR_FRESHRSS_PASSWORD}}";
                        }
                      ];
                    };
                  }
                ];
              }
              {
                Downloads = [
                  {
                    Transmission = {
                      href = "http://${config.media-server.transmission.host}";
                      description = "Torrent Management";
                      widgets = [
                        {
                          type = "transmission";
                          url = "http://transmission.media.svc.cluster.local";
                        }
                      ];
                    };
                  }
                  {
                    Seerr = {
                      href = "http://${config.media-server.seerr.host}";
                      description = "Request Movies & TV Shows";
                      widgets = [
                        {
                          type = "seerr";
                          url = "http://seerr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_SEERR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Prowlarr = {
                      href = "http://${config.media-server.prowlarr.host}";
                      description = "Indexer Management";
                      widgets = [
                        {
                          type = "prowlarr";
                          url = "http://prowlarr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_PROWLARR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Radarr = {
                      href = "http://${config.media-server.radarr.host}";
                      description = "Movie Management";
                      widgets = [
                        {
                          type = "radarr";
                          url = "http://radarr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_RADARR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Sonarr = {
                      href = "http://${config.media-server.sonarr.host}";
                      description = "TV Show Management";
                      widgets = [
                        {
                          type = "sonarr";
                          url = "http://sonarr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_SONARR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Lidarr = {
                      href = "http://${config.media-server.lidarr.host}";
                      description = "Music Management";
                      widgets = [
                        {
                          type = "lidarr";
                          url = "http://lidarr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_LIDARR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Bazarr = {
                      href = "http://${config.media-server.bazarr.host}";
                      description = "Subtitle Management";
                      widgets = [
                        {
                          type = "bazarr";
                          url = "http://bazarr.media.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_BAZARR_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Shelfmark = {
                      href = "http://${config.media-server.shelfmark.host}";
                      description = "E-Book & Audiobook Management";
                    };
                  }
                ];
              }
              {
                Infrastructure = [
                  {
                    Grafana = {
                      href = "http://${config.monitoring.grafana.host}";
                      description = "Dashboards";
                      widgets = [
                        {
                          type = "grafana";
                          url = "http://grafana.monitoring.svc.cluster.local";
                          alerts = "alertmanager";
                          username = "{{HOMEPAGE_VAR_GRAFANA_USERNAME}}";
                          password = "{{HOMEPAGE_VAR_GRAFANA_PASSWORD}}";
                        }
                      ];
                    };
                  }
                  {
                    Prometheus = {
                      href = "http://${config.monitoring.prometheus.host}";
                      description = "Metrics Server";
                      widgets = [
                        {
                          type = "prometheus";
                          url = "http://prometheus.monitoring.svc.cluster.local";
                        }
                      ];
                    };
                  }
                  {
                    Alloy = {
                      href = "http://${config.monitoring.alloy.host}";
                      description = "Logging Agent";
                    };
                  }
                  {
                    Longhorn = {
                      href = "http://${config.longhorn.host}";
                      description = "Volume Management";
                    };
                  }
                  {
                    Garage = {
                      href = "http://${config.garage.host}:3903/ui/";
                      description = "S3 Compatible Block Storage";
                    };
                  }
                  {
                    Netbird = {
                      href = "https://app.netbird.io/";
                      description = "Wireguard Tunneled Networking";
                    };
                  }
                ];
              }
            ];
          }
        ];
      };
    };
}
