{
  flake.modules.nixos.homepage-homepage-widgets =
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
              name = "homepage-widgets";
              namespace = "homepage";
            };
            data."widgets.yaml" = builtins.toJSON [
              {
                resources = {
                  uptime = true;
                  cputemp = true;
                  cpu = true;
                  memory = true;
                  tempmin = 0;
                  tempmax = 100;
                };
              }
              {
                resources = {
                  disk = "/storage";
                  expanded = true;
                };
              }
              {
                longhorn = {
                  url = "http://192.168.1.201";
                  expanded = true;
                  nodes = true;
                  total = false;
                };
              }
              {
                search = {
                  provider = "google";
                  focus = true;
                  showSearchSuggestions = true;
                  target = "_blank";
                };
              }
            ];
          }
        ];
      };
    };
}
