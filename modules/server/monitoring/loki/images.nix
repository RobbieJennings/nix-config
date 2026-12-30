{
  flake.modules.nixos.loki-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      lokiImages = {
        lokiImage = pkgs.dockerTools.pullImage {
          imageName = "grafana/loki";
          imageDigest = "sha256:4c86f2ad5003304c8da84d29da2279b04eb999d716f8089c88e4fa4a44b0781e";
          hash = "sha256-TIR+i8Wu9lxvy415AvOy1bUFv11PaIZ6BfKcuhUBhAI=";
          finalImageTag = "3.7.11";
          arch = "amd64";
        };
        lokiCanaryImage = pkgs.dockerTools.pullImage {
          imageName = "grafana/loki-canary";
          imageDigest = "sha256:2f68b6884874ad79c0dc1b26b55d997575df243455d80bd78065acab7a3e0d09";
          hash = "sha256-EcY0dKz1JGCeGQslAHjx6ZWIf4bHnAhSsFOq1koNEtk=";
          finalImageTag = "3.7.11";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.lokiImages = lokiImages;
        services.k3s = lib.mkIf config.monitoring.loki.enable {
          images = builtins.attrValues lokiImages;
        };
      };
    };
}
