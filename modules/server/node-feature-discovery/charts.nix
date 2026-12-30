{
  flake.modules.nixos.node-feature-discovery-charts =
    {
      config,
      lib,
      ...
    }:
    let
      nodeFeatureDiscoveryChart = {
        name = "node-feature-discovery";
        repo = "oci://registry.k8s.io/nfd/charts/node-feature-discovery";
        version = "0.20.1";
        hash = "sha256-+24LzBfqzA3HvgQiIEptUNGaBqOga0DGHIVv806I1RA=";
      };
    in
    {
      config = lib.mkIf config.node-feature-discovery.enable {
        services.k3s.autoDeployCharts = {
          node-feature-discovery = nodeFeatureDiscoveryChart // {
            targetNamespace = "node-feature-discovery";
            createNamespace = true;
          };
        };
      };
    };
}
