{
  flake.modules.nixos.node-feature-discovery-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      nodeFeatureDiscoveryImages = {
        nodeFeatureDiscoveryImage = pkgs.dockerTools.pullImage {
          imageName = "registry.k8s.io/nfd/node-feature-discovery";
          imageDigest = "sha256:6fc5c9af9176e1acb5ce57a4a1d0c0d3eb25cd34f5bdd0efefebf0efe45a8379";
          hash = "sha256-lb/te9GW6lt3Yrh+NWCmel6MJ70YfMiaAycUsG52nuo=";
          finalImageTag = "v0.20.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.nodeFeatureDiscoveryImages = nodeFeatureDiscoveryImages;
        services.k3s = lib.mkIf config.node-feature-discovery.enable {
          images = builtins.attrValues nodeFeatureDiscoveryImages;
        };
      };
    };
}
