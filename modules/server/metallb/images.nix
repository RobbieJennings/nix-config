{
  flake.modules.nixos.metallb-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      metallbImages = {
        controllerImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/metallb/controller";
          imageDigest = "sha256:34a6f107f29c4fc6e9d084a7f3bdb781aae7b5ee2b534195a2775ab68c09c503";
          hash = "sha256-+QO/3S86IkeQ33/rCMqAjxjZEhe164zKJsH7rqHKkYU=";
          finalImageTag = "v0.16.2";
          arch = "amd64";
        };
        speakerImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/metallb/speaker";
          imageDigest = "sha256:01666518b091a6651d68891c802db84b2219495d7e0e41c2e61c46f9976be231";
          hash = "sha256-iew8up5+OHMX7Whh4xeIGUgo/W/CNtXBHHawGU8BpG8=";
          finalImageTag = "v0.16.2";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.metallbImages = metallbImages;
        services.k3s = lib.mkIf config.metallb.enable {
          images = builtins.attrValues metallbImages;
        };
      };
    };
}
