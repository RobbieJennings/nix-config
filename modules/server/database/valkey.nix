# Factory module for use when valkey-cluster is not supported
# as operator cannot be used to deploy standalone valkey instances
{
  config.flake.factory.valkey =
    {
      moduleName,
      namespace,
      values,
    }:
    {
      lib,
      config,
      ...
    }:
    let
      chart = {
        name = "valkey";
        repo = "https://valkey.io/valkey-helm";
        version = "1.1.1";
        hash = "sha256-ibeY7KnpqsOnzV4Wi9THkTEhD7z/sQqFSPisRmZb8QY=";
      };
    in
    {
      config = lib.mkIf config.${moduleName}.enable {
        services.k3s = {
          autoDeployCharts = {
            "${namespace}-valkey" = chart // {
              targetNamespace = namespace;
              createNamespace = true;
              values = values // {
                image =
                  values.image or {
                    repository = config._module.args.valkeyImages.valkeyImage.imageName;
                    tag = config._module.args.valkeyImages.valkeyImage.imageTag;
                  };
                resources = values.resources or config.server.resources.profiles.cache;
                metrics =
                  values.metrics or {
                    enabled = true;
                    exporter.image = {
                      registry = "ghcr.io";
                      repository = "oliver006/redis_exporter";
                      tag = config._module.args.valkeyImages.exporterImage.imageTag;
                    };
                  };
              };
              extraDeploy = [
                {
                  apiVersion = "monitoring.coreos.com/v1";
                  kind = "PodMonitor";
                  metadata = {
                    name = "${namespace}-valkey-prometheus-podmonitor";
                    namespace = "monitoring";
                    labels.release = "prometheus";
                  };
                  spec = {
                    selector.matchLabels = {
                      "app.kubernetes.io/name" = "valkey";
                      "app.kubernetes.io/instance" = "${namespace}-valkey";
                    };
                    namespaceSelector.matchNames = [ namespace ];
                    podMetricsEndpoints = [
                      { port = "metrics"; }
                    ];
                  };
                }
              ];
            };
          };
        };
      };
    };
}
