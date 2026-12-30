{
  flake.modules.nixos.metallb-charts =
    {
      config,
      lib,
      ...
    }:
    let
      metallbChart = {
        name = "metallb";
        repo = "https://metallb.github.io/metallb";
        version = "0.16.2";
        hash = "sha256-lmZ6gQvfm50ebTIK8WpOZsY7pWMBvCEAXmRc16HCmKQ=";
      };
    in
    {
      config = lib.mkIf config.metallb.enable {
        services.k3s.autoDeployCharts = {
          metallb = metallbChart // {
            targetNamespace = "metallb-system";
            createNamespace = true;
          };
        };
      };
    };
}
