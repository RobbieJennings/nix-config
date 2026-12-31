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
                      icon = "sh-jellyfin";
                      href = "https://${config.media-server.jellyfin.host}/Moonfin/Web";
                      siteMonitor = "http://jellyfin.media.svc.cluster.local";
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
                    "Calibre-Web Automated" = {
                      icon = "sh-calibre-web-automated-book-downloader";
                      href = "https://${config.media-server.calibre-web-automated.host}";
                      siteMonitor = "http://calibre-web-automated.media.svc.cluster.local";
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
                      icon = "sh-audiobookshelf";
                      href = "https://${config.media-server.audiobookshelf.host}";
                      siteMonitor = "http://audiobookshelf.media.svc.cluster.local";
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
                      icon = "sh-nextcloud";
                      href = "https://${config.nextcloud.host}";
                      siteMonitor = "http://nextcloud.nextcloud.svc.cluster.local/status.php";
                      description = "Cloud Storage";
                      widgets = [
                        {
                          type = "nextcloud";
                          url = "http://nextcloud.nextcloud.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_NEXTCLOUD_KEY}}";
                        }
                      ];
                    };
                  }
                  {
                    Immich = {
                      icon = "sh-immich";
                      href = "https://${config.immich.host}";
                      siteMonitor = "http://immich.immich.svc.cluster.local";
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
                      icon = "sh-forgejo";
                      href = "https://${config.forgejo.host}";
                      siteMonitor = "http://forgejo.forgejo.svc.cluster.local";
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
                      icon = "sh-freshrss";
                      href = "https://${config.freshrss.host}";
                      siteMonitor = "http://freshrss.freshrss.svc.cluster.local";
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
                  {
                    Linkwarden = {
                      icon = "sh-linkwarden";
                      href = "https://${config.linkwarden.host}";
                      siteMonitor = "http://linkwarden.linkwarden.svc.cluster.local";
                      description = "Bookmark Management";
                      widgets = [
                        {
                          type = "linkwarden";
                          url = "http://linkwarden.linkwarden.svc.cluster.local";
                          key = "{{HOMEPAGE_VAR_LINKWARDEN_KEY}}";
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
                      icon = "sh-transmission";
                      href = "https://${config.media-server.transmission.host}";
                      siteMonitor = "http://transmission.media.svc.cluster.local";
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
                      icon = "sh-seerr";
                      href = "https://${config.media-server.seerr.host}";
                      siteMonitor = "http://seerr.media.svc.cluster.local";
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
                      icon = "sh-prowlarr";
                      href = "https://${config.media-server.prowlarr.host}";
                      siteMonitor = "http://prowlarr.media.svc.cluster.local";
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
                      icon = "sh-radarr";
                      href = "https://${config.media-server.radarr.host}";
                      siteMonitor = "http://radarr.media.svc.cluster.local";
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
                      icon = "sh-sonarr";
                      href = "https://${config.media-server.sonarr.host}";
                      siteMonitor = "http://sonarr.media.svc.cluster.local";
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
                      icon = "sh-lidarr";
                      href = "https://${config.media-server.lidarr.host}";
                      siteMonitor = "http://lidarr.media.svc.cluster.local";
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
                      icon = "sh-bazarr";
                      href = "https://${config.media-server.bazarr.host}";
                      siteMonitor = "http://bazarr.media.svc.cluster.local";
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
                      icon = "sh-shelfmark";
                      href = "https://${config.media-server.shelfmark.host}";
                      siteMonitor = "http://shelfmark.media.svc.cluster.local";
                      description = "E-Book & Audiobook Management";
                    };
                  }
                ];
              }
              {
                Infrastructure = [
                  {
                    "AdGuard Home" = {
                      icon = "sh-adguard-home";
                      href = "https://${config.adguard-home.host}";
                      siteMonitor = "http://adguard-home.adguard-home.svc.cluster.local";
                      description = "DNS Ad Blocking";
                      widgets = [
                        {
                          type = "adguard";
                          url = "http://adguard-home.adguard-home.svc.cluster.local";
                          username = "{{HOMEPAGE_VAR_ADGUARD_HOME_USERNAME}}";
                          password = "{{HOMEPAGE_VAR_ADGUARD_HOME_PASSWORD}}";
                        }
                      ];
                    };
                  }
                  {
                    Grafana = {
                      icon = "sh-grafana";
                      href = "https://${config.monitoring.grafana.host}";
                      siteMonitor = "http://grafana.monitoring.svc.cluster.local";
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
                      icon = "sh-prometheus";
                      href = "https://${config.monitoring.prometheus.host}";
                      siteMonitor = "http://prometheus.monitoring.svc.cluster.local";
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
                      icon = "sh-grafana-alloy";
                      href = "https://${config.monitoring.alloy.host}";
                      siteMonitor = "http://alloy.monitoring.svc.cluster.local";
                      description = "Logging Agent";
                    };
                  }
                  {
                    Longhorn = {
                      icon = "sh-rancher-longhorn";
                      href = "https://${config.longhorn.host}";
                      siteMonitor = "http://longhorn.longhorn-system.svc.cluster.local";
                      description = "Volume Management";
                    };
                  }
                  {
                    Garage = {
                      icon = "sh-garage";
                      href = "https://${config.garage.host}/ui/";
                      siteMonitor = "http://garage.garage.svc.cluster.local:3900";
                      description = "S3 Compatible Block Storage";
                    };
                  }
                  {
                    Vaultwarden = {
                      icon = "sh-vaultwarden";
                      href = "https://${config.vaultwarden.host}";
                      siteMonitor = "http://vaultwarden.vaultwarden.svc.cluster.local/alive";
                      description = "Password Management";
                    };
                  }
                  {
                    Netbird = {
                      icon = "sh-netbird";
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
