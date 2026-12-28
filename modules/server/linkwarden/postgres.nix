{
  self,
  ...
}:
{
  flake.modules.nixos.linkwarden-postgres =
    {
      config,
      lib,
      ...
    }:
    {
      options.linkwarden = {
        initdb.enable = lib.mkEnableOption "initialize fresh postgres database for Linkwarden";
        postgresBackupServerName = lib.mkOption {
          type = lib.types.str;
          default = "linkwarden-postgres-backup-1";
          description = "Name of Barman backup server (must change before each restore)";
        };
        postgresSourceServerName = lib.mkOption {
          type = lib.types.str;
          default = "linkwarden-postgres-backup-0";
          description = "Name of Barman source server (must match previous backup server name)";
        };
        postgresResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.dbSmall;
          description = "Resource profile for Linkwarden's CNPG database";
        };
        barmanResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for Linkwarden's Barman backup sidecar";
        };
      };

      config = lib.mkIf config.linkwarden.enable {
        services.k3s.manifests.linkwarden.content = [
          {
            apiVersion = "postgresql.cnpg.io/v1";
            kind = "Cluster";
            metadata = {
              namespace = "linkwarden";
              name = "linkwarden-postgres";
            };
            spec = {
              instances = 1;
              imageCatalogRef = {
                apiGroup = "postgresql.cnpg.io";
                kind = "ClusterImageCatalog";
                name = "postgresql-global";
                major = 18;
              };
              storage = {
                pvcTemplate = {
                  resources.requests.storage = config.linkwarden.postgresVolumeSize;
                  accessModes = [ "ReadWriteOnce" ];
                  volumeName = "linkwarden-pg-pv";
                };
              };
              managed.roles = [
                {
                  name = "linkwarden";
                  passwordSecret.name = "linkwarden-secrets";
                  superuser = false;
                  login = true;
                }
              ];
              bootstrap =
                if config.linkwarden.initdb.enable then
                  {
                    initdb = {
                      database = "linkwarden";
                      owner = "linkwarden";
                      secret.name = "linkwarden-secrets";
                    };
                  }
                else
                  {
                    recovery.source = "source";
                  };
              plugins = [
                {
                  name = "barman-cloud.cloudnative-pg.io";
                  isWALArchiver = true;
                  parameters = {
                    barmanObjectName = "garage-store";
                    serverName = config.linkwarden.postgresBackupServerName;
                  };
                }
              ];
              externalClusters = [
                {
                  name = "source";
                  plugin = {
                    name = "barman-cloud.cloudnative-pg.io";
                    parameters = {
                      barmanObjectName = "garage-store";
                      serverName = config.linkwarden.postgresSourceServerName;
                    };
                  };
                }
              ];
              resources = config.linkwarden.postgresResources;
            };
          }
          {
            apiVersion = "barmancloud.cnpg.io/v1";
            kind = "ObjectStore";
            metadata = {
              name = "garage-store";
              namespace = "linkwarden";
            };
            spec = {
              configuration = {
                destinationPath = "s3://linkwarden-postgres-bucket/";
                endpointURL = "http://garage.garage.svc.cluster.local:3900";
                s3Credentials = {
                  accessKeyId = {
                    name = "linkwarden-secrets";
                    key = "AWS_ACCESS_KEY_ID";
                  };
                  secretAccessKey = {
                    name = "linkwarden-secrets";
                    key = "AWS_SECRET_ACCESS_KEY";
                  };
                  region = {
                    name = "linkwarden-secrets";
                    key = "AWS_REGION";
                  };
                };
                wal.compression = "gzip";
              };
              retentionPolicy = "30d";
              instanceSidecarConfiguration.resources = config.linkwarden.barmanResources;
            };
          }
          {
            apiVersion = "postgresql.cnpg.io/v1";
            kind = "ScheduledBackup";
            metadata = {
              name = "linkwarden-postgres-backup";
              namespace = "linkwarden";
            };
            spec = {
              cluster.name = "linkwarden-postgres";
              method = "plugin";
              pluginConfiguration.name = "barman-cloud.cloudnative-pg.io";
              backupOwnerReference = "self";
              schedule = "0 0 0 * * *";
            };
          }
          {
            apiVersion = "monitoring.coreos.com/v1";
            kind = "PodMonitor";
            metadata = {
              name = "linkwarden-postgres-prometheus-podmonitor";
              namespace = "monitoring";
              labels.release = "prometheus";
            };
            spec = {
              selector.matchLabels = {
                "cnpg.io/cluster" = "linkwarden-postgres";
              };
              namespaceSelector.matchNames = [ "linkwarden" ];
              podMetricsEndpoints = [
                { port = "metrics"; }
              ];
            };
          }
        ];
      };
    };
}
