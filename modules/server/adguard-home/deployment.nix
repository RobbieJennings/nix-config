{
  self,
  ...
}:
{
  flake.modules.nixos.adguard-home-deployment =
    {
      config,
      lib,
      ...
    }:
    {
      options.adguard-home = {
        resources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for AdGuard Home";
        };
      };

      config = lib.mkIf config.adguard-home.enable {
        services.k3s.manifests.adguard-home.content = [
          {
            apiVersion = "apps/v1";
            kind = "Deployment";
            metadata = {
              name = "adguard-home";
              namespace = "adguard-home";
            };
            spec = {
              replicas = 1;
              selector.matchLabels.app = "adguard-home";
              template = {
                metadata.labels.app = "adguard-home";
                spec = {
                  containers = [
                    {
                      name = "adguard-home";
                      image = "${config._module.args.adguardHomeImages.adguardHomeImage.imageName}:${config._module.args.adguardHomeImages.adguardHomeImage.imageTag}";
                      ports = [
                        {
                          name = "dns-tcp";
                          containerPort = 53;
                          protocol = "TCP";
                        }
                        {
                          name = "dns-udp";
                          containerPort = 53;
                          protocol = "UDP";
                        }
                        {
                          name = "web";
                          containerPort = 3000;
                          protocol = "TCP";
                        }
                        {
                          name = "http";
                          containerPort = 80;
                          protocol = "TCP";
                        }
                      ];
                      startupProbe = {
                        exec.command = [
                          "/bin/sh"
                          "-c"
                          "nc -z 127.0.0.1 80 || nc -z 127.0.0.1 3000"
                        ];
                        failureThreshold = 30;
                        periodSeconds = 5;
                      };
                      readinessProbe = {
                        exec.command = [
                          "/bin/sh"
                          "-c"
                          "nc -z 127.0.0.1 80 || nc -z 127.0.0.1 3000"
                        ];
                        initialDelaySeconds = 5;
                        periodSeconds = 10;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      livenessProbe = {
                        exec.command = [
                          "/bin/sh"
                          "-c"
                          "nc -z 127.0.0.1 80 || nc -z 127.0.0.1 3000"
                        ];
                        initialDelaySeconds = 30;
                        periodSeconds = 20;
                        timeoutSeconds = 2;
                        failureThreshold = 3;
                      };
                      resources = config.adguard-home.resources;
                      volumeMounts = [
                        {
                          name = "config";
                          mountPath = "/opt/adguardhome/conf";
                          subPath = "conf";
                        }
                        {
                          name = "config";
                          mountPath = "/opt/adguardhome/work";
                          subPath = "work";
                        }
                      ];
                    }
                  ];
                  volumes = [
                    {
                      name = "config";
                      persistentVolumeClaim.claimName = "adguard-home-pvc";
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
