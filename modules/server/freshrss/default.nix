{
  self,
  ...
}:
{
  flake.modules.nixos.freshrss =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.freshrss-namespace
        self.modules.nixos.freshrss-images
        self.modules.nixos.freshrss-deployment
        self.modules.nixos.freshrss-services
        self.modules.nixos.freshrss-ingress
        self.modules.nixos.freshrss-persistence
        self.modules.nixos.freshrss-secrets
        self.modules.nixos.freshrss-cronjob
      ];

      options.freshrss = {
        enable = lib.mkEnableOption "FreshRSS deployment on k3s";
      };
    };
}
