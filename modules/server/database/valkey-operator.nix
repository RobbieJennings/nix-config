{
  self,
  ...
}:
{
  flake.modules.nixos.valkey-operator =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      chart = {
        name = "valkey-operator";
        repo = "https://valkey.io/valkey-helm";
        version = "0.10.1";
        hash = "sha256-0nE0lzbne0zNRSPtP3uPNkgkLKeiqNPY958KI/fYkaE=";
      };
      valkeyImages = {
        operatorImage = pkgs.dockerTools.pullImage {
          imageName = "ghcr.io/valkey-io/valkey-operator";
          imageDigest = "sha256:677e1b9e3e4a97291a256128eb69eaf88e059fb747c302e3466cdbb53eb23367";
          hash = "sha256-51aRvkvVGEB8snJNL7vYutDUfRlOKVcvDPx51ceka98=";
          finalImageTag = "v0.10.0";
          arch = "amd64";
        };
        valkeyImage = pkgs.dockerTools.pullImage {
          imageName = "valkey/valkey";
          imageDigest = "sha256:4f4df4329a2987d49cc51196136f523cbba2f8bd331cca23a7d85ca058e2d28d";
          hash = "sha256-O9lG637ePP2auCfnJKFkaWYz4KoXJqU5LdBM45AttOo=";
          finalImageTag = "9.2.2";
          arch = "amd64";
        };
        exporterImage = pkgs.dockerTools.pullImage {
          imageName = "oliver006/redis_exporter";
          imageDigest = "sha256:84e03303fc739516f5c91f8f7fb272d8976188830dcbb89c4e37eef67333d92a";
          hash = "sha256-WmM5GEcDxHXRkCNeg6FU5ObL9nNsPrz2zgbaqdrTG8g=";
          finalImageTag = "v1.101.0";
          arch = "amd64";
        };
      };
    in
    {
      options.valkey-operator = {
        enable = lib.mkEnableOption "valkey-operator helm chart on k3s";
        operatorResources = lib.mkOption {
          type = self.lib.types.resourceProfile;
          default = config.server.resources.profiles.infraLarge;
          description = "Resource profile for Valkey operator";
        };
      };

      config = {
        _module.args.valkeyImages = valkeyImages;
        services.k3s = lib.mkIf config.valkey-operator.enable {
          images = builtins.attrValues valkeyImages;
          autoDeployCharts = {
            valkey-operator = chart // {
              targetNamespace = "valkey-operator-system";
              createNamespace = true;
              values = {
                image = {
                  repository = valkeyImages.operatorImage.imageName;
                  tag = valkeyImages.operatorImage.imageTag;
                };
                resources = config.valkey-operator.operatorResources;
              };
            };
          };
        };
      };
    };
}
