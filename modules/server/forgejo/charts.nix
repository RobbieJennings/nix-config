{
  flake.modules.nixos.forgejo-charts =
    {
      config,
      lib,
      ...
    }:
    let
      forgejoChart = {
        name = "forgejo";
        repo = "oci://code.forgejo.org/forgejo-helm/forgejo";
        version = "17.3.5";
        hash = "sha256-WMzFrF171+r1sZURigQGWsLsfIdO6qDUyCW2BYWE3Ww=";
      };
    in
    {
      config = lib.mkIf config.forgejo.enable {
        services.k3s.autoDeployCharts = {
          forgejo = forgejoChart // {
            targetNamespace = "forgejo";
            createNamespace = true;
          };
        };
      };
    };
}
