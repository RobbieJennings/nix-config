{
  self,
  ...
}:
{
  flake.modules.nixos.node-feature-discovery =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.node-feature-discovery-charts
        self.modules.nixos.node-feature-discovery-images
        self.modules.nixos.node-feature-discovery-settings
      ];

      options.node-feature-discovery = {
        enable = lib.mkEnableOption "Node feature discovery helm chart on k3s";
      };
    };
}
