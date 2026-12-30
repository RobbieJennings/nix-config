{
  flake.modules.nixos.transmission-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      transmissionImages = {
        transmissionImage = pkgs.dockerTools.pullImage {
          imageName = "linuxserver/transmission";
          imageDigest = "sha256:53e08c2847a9208e8b94c554d92c115b1b4f0c72a74918b980ed8e6b1471ed62";
          hash = "sha256-d4cazLAOeDdhO4/mLSouXHKWxESSD50ba0yfy3F8M3g=";
          finalImageTag = "4.1.5-r0-ls378";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.transmissionImages = transmissionImages;
        services.k3s = lib.mkIf (config.media-server.enable && config.media-server.transmission.enable) {
          images = builtins.attrValues transmissionImages;
        };
      };
    };
}
