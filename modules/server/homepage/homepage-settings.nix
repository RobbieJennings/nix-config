{
  flake.modules.nixos.homepage-homepage-settings =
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
              name = "homepage-settings";
              namespace = "homepage";
            };
            data."settings.yaml" = builtins.toJSON {
              title = "Homelab";
              theme = "dark";
              color = "neutral";
              headerStyle = "clean";
              cardStyle = "hairline";
              blockStyle = "refined";
              useEqualHeights = true;
              statusStyle = "dot";
              hideVersion = true;
              layout = [
                {
                  Services = {
                    style = "row";
                    columns = 2;
                  };
                }
                {
                  Downloads = {
                    style = "row";
                    columns = 2;
                  };
                }
                {
                  Infrastructure = {
                    style = "row";
                    columns = 2;
                  };
                }
              ];
              providers = {
                longhorn.url = "http://longhorn.longhorn-system.svc.cluster.local";
              };
            };
          }
        ];
      };
    };
}
