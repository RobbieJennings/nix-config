{
  self,
  ...
}:
{
  flake.modules.nixos.blog =
    {
      lib,
      ...
    }:
    {
      imports = [
        self.modules.nixos.blog-namespace
        self.modules.nixos.blog-images
        self.modules.nixos.blog-deployment
        self.modules.nixos.blog-services
        self.modules.nixos.blog-ingress
      ];

      options.blog = {
        enable = lib.mkEnableOption "Blog deployment on k3s";
      };
    };
}
