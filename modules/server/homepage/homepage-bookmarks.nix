{
  flake.modules.nixos.homepage-homepage-bookmarks =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf config.homepage.enable {
        services.k3s.manifests.homepage.content = [
          {
            apiVersion = "v1";
            kind = "ConfigMap";
            metadata = {
              name = "homepage-bookmarks";
              namespace = "homepage";
            };
            data."bookmarks.yaml" = builtins.toJSON [ ];
          }
        ];
      };
    };
}
