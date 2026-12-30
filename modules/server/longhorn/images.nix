{
  flake.modules.nixos.longhorn-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      longhornImages = {
        csiAttacherImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/csi-attacher";
          imageDigest = "sha256:636220028d0d9237af3e81d1d19d3ca2b2def1563b0619ade4f80437403a72c7";
          hash = "sha256-NZLh7yRFyXJh3C1dutDi8K4MCHfSAYzgNEBYVDsbe0U=";
          finalImageTag = "v4.13.1-20261210";
          arch = "amd64";
        };
        csiNodeDriverRegistrarImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/csi-node-driver-registrar";
          imageDigest = "sha256:3bf669e6d40f92a84696454036129693fe91d9a2678fab4ee122f358d4039bdc";
          hash = "sha256-zYyYh6epqB05xTWCz4jMq1/CNxs9h0T1ZcwtmmDb1LQ=";
          finalImageTag = "v2.18.1-20261210";
          arch = "amd64";
        };
        csiProvisionerImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/csi-provisioner";
          imageDigest = "sha256:b31cce2b41b8871bb3f59a64d69a508b4f51ac5792a810842cb80e004b5bf558";
          hash = "sha256-FioGOJoGuOfYw/ZKzVcCzdy27uj++XpLUW7KS1G+Fgo=";
          finalImageTag = "v6.4.1-20261210";
          arch = "amd64";
        };
        csiResizerImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/csi-resizer";
          imageDigest = "sha256:92fdd70b7a1dd0abec56e60a484a1a3de0aaef4e8360bd516d8366596202a746";
          hash = "sha256-VkarSD8v+K37yTBvMcwDjUq6+h11am/Y4AY6LQP5v8k=";
          finalImageTag = "v2.3.1-20261210";
          arch = "amd64";
        };
        csiSnapshotterImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/csi-snapshotter";
          imageDigest = "sha256:97b8c8e099ae4609a0ba678c9237ac0a7b892431ef4417041966be0b71e05bb3";
          hash = "sha256-4EHNAuzwRDb+t1dIMnUgr/ccUj18a++ud1geO1C/o2E=";
          finalImageTag = "v8.7.1-20261210";
          arch = "amd64";
        };
        csiLivenessProbeImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/livenessprobe";
          imageDigest = "sha256:a2f279bac96ebefc6268ae78e2e593bc09e11e60a3bb96112398fb89624b6913";
          hash = "sha256-nLI7GknL6FO1L6y+jaaZWCEC0NNctEVMZxyXheEFBcc=";
          finalImageTag = "v2.20.1-20261210";
          arch = "amd64";
        };
        longhornEngineImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/longhorn-engine";
          imageDigest = "sha256:292e7aedc43c47c5a8d2625b8ec84287cce455c1d864c8a869d0a10b38d0342d";
          hash = "sha256-FzpEBoGp24/aJ1l39PSG1cEB3IAaUyC9iDbwGLRtNiE=";
          finalImageTag = "v1.13.1";
          arch = "amd64";
        };
        longhornInstanceManagerImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/longhorn-instance-manager";
          imageDigest = "sha256:3525ad5b64c8de32d8d2f72a0660884140c4ea21adc0a6913f910cb7ae0475ce";
          hash = "sha256-W1hBwyLDdFkssQ2QmJiLxrzd7mV/WLU1pz5CkJ1L+qw=";
          finalImageTag = "v1.13.1";
          arch = "amd64";
        };
        longhornManagerImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/longhorn-manager";
          imageDigest = "sha256:3f09dedea6a8615ec696c934361d0c152494d1e6336da92e1f90d748b20e5ff9";
          hash = "sha256-LCEeWGdakEIg72MhskbpPtYGH8p46l5xDjnfHqOGtZ0=";
          finalImageTag = "v1.13.1";
          arch = "amd64";
        };
        longhornShareManagerImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/longhorn-share-manager";
          imageDigest = "sha256:54a09fa3b02e19e6307ac2aaf7f6f03bd6b7ed0924efd45b8b2c7be72290ecba";
          hash = "sha256-liySM0+sQSLCc2U+VWGY/o+3R0AUA6RCi8cUy4ADH4g=";
          finalImageTag = "v1.13.1";
          arch = "amd64";
        };
        longhornUiImage = pkgs.dockerTools.pullImage {
          imageName = "longhornio/longhorn-ui";
          imageDigest = "sha256:9fd7f90c9fbd2720b7ca8787833a10199271edae51b2cb4c8efd8e45daa87c97";
          hash = "sha256-MsnAa05QVFQUKOtlQGtgO3oKnDjMu8ro9hftNNYk8/8=";
          finalImageTag = "v1.13.1";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.longhornImages = longhornImages;
        services.k3s = lib.mkIf config.longhorn.enable {
          images = builtins.attrValues longhornImages;
        };
      };
    };
}
