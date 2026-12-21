{
  self,
  ...
}:
{
  flake.modules.nixos.cert-manager =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.cert-manager-charts
        self.modules.nixos.cert-manager-images
        self.modules.nixos.cert-manager-settings
        self.modules.nixos.cert-manager-secrets
        self.modules.nixos.cert-manager-cluster-issuer
      ];

      options.cert-manager = {
        enable = lib.mkEnableOption "Cert-manager helm chart on k3s";
      };
    };
}
