{
  flake.modules.nixos.longhorn-charts =
    {
      config,
      lib,
      ...
    }:
    let
      longhornChart = {
        name = "longhorn";
        repo = "https://charts.longhorn.io";
        version = "1.13.1";
        hash = "sha256-jx/OaVnLb9kAIT1WormuOXZDAr/CbwjfboHRLH+DT00=";
      };
    in
    {
      config = lib.mkIf config.longhorn.enable {
        services.k3s.autoDeployCharts = {
          longhorn = longhornChart // {
            targetNamespace = "longhorn-system";
            createNamespace = true;
          };
        };
      };
    };
}
