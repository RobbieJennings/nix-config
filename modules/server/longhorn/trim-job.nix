{
  flake.modules.nixos.longhorn-trim-job =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.longhorn.enable {
        services.k3s.autoDeployCharts.longhorn.extraDeploy = [
          {
            apiVersion = "longhorn.io/v1beta2";
            kind = "RecurringJob";
            metadata = {
              name = "filesystem-trim";
              namespace = "longhorn-system";
            };
            spec = {
              cron = "0 3 * * *";
              task = "filesystem-trim";
              groups = [ "default" ];
              retain = 0;
              concurrency = 2;
            };
          }
        ];
      };
    };
}
