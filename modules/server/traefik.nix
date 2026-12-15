{
  flake.modules.nixos.traefik-values =
    {
      config,
      lib,
      ...
    }:
    {
      options.services.k3s.traefikHelmValues = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Values for the Traefik Helm Chart";
      };

      config.services.k3s = lib.mkIf config.services.k3s.enable {
        traefikHelmValues = {
          ports = {
            web.enabled = lib.mkDefault false;
            websecure.enabled = lib.mkDefault false;
            traefik.enabled = lib.mkDefault false;
          };
        };
        manifests.traefik-config.content = {
          apiVersion = "helm.cattle.io/v1";
          kind = "HelmChartConfig";
          metadata = {
            name = "traefik";
            namespace = "kube-system";
          };
          spec.valuesContent = builtins.toJSON config.services.k3s.traefikHelmValues;
        };
      };
    };
}
