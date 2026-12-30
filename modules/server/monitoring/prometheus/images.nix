{
  flake.modules.nixos.prometheus-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      prometheusImages = {
        prometheusImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/prometheus/prometheus";
          imageDigest = "sha256:733d21052814f68f8d65a336342f7f6e946a9c0575cf5a61da8a5f81dec9dba7";
          hash = "sha256-mjzdFR8ZilPEx3NFblmC4E2EIkZTgWK7g/WIhb2C/Q4=";
          finalImageTag = "v3.17.0-distroless";
          arch = "amd64";
        };
        alertmanagerImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/prometheus/alertmanager";
          imageDigest = "sha256:5d57a25a99ac084a36319709404298a93cfe6f04b676724828457059aeb82983";
          hash = "sha256-DYWyDNLeeU/gVeAlySckn1NNzGQ8s5iVcQ0tOENjsV4=";
          finalImageTag = "v0.35.1-distroless";
          arch = "amd64";
        };
        nodeExporterImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/prometheus/node-exporter";
          imageDigest = "sha256:dbc46b5381ae47c5634a6ad16d7b4862191979b0ba4f4cfbdee85e5aa2fcd1e3";
          hash = "sha256-h0IbxOZoQ6Wh1LdRkPC5mkBdnjavgldi1cKcCzseJnA=";
          finalImageTag = "v1.13.1-distroless";
          arch = "amd64";
        };
        kubeStateMetricsImage = pkgs.dockerTools.pullImage {
          imageName = "registry.k8s.io/kube-state-metrics/kube-state-metrics";
          imageDigest = "sha256:f087de8d12aa88c73469aaec9e72371c299bab95ee662144ba7a31ce848b0b47";
          hash = "sha256-7QdWIvy7A+nlIfuRrVLFS6GxEhHDEFTrFXs4ivlfUCM=";
          finalImageTag = "v2.21.0";
          arch = "amd64";
        };
        prometheusOperatorImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/prometheus-operator/prometheus-operator";
          imageDigest = "sha256:a723905fc35f36f63aad2cfbf2487d284fc0f5250ab64995581798a4750aabb0";
          hash = "sha256-tinKnSl6+kRK9Rdf25YN2qAyN8wMFRo/qhX+3xFnIG0=";
          finalImageTag = "v0.96.0";
          arch = "amd64";
        };
        prometheusConfigReloaderImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/prometheus-operator/prometheus-config-reloader";
          imageDigest = "sha256:02d6d5a3370df886addab82bc6c117c7b103899964e886d919a12bdd3a775a2d";
          hash = "sha256-4BO8fHiWbj8+hxjo9y4tnm/fuiW6M7urlV5H6Vg3HWg=";
          finalImageTag = "v0.96.0";
          arch = "amd64";
        };
        thanosImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/thanos/thanos";
          imageDigest = "sha256:0a546b98a8dd47735456ab389983675ee363d68127e334937a9fceeea10da5e7";
          hash = "sha256-1trFiWWuxTlxiIyAH3h6tm+1qTDyI9Eu9oPwQnneHcU=";
          finalImageTag = "v0.42.5";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.prometheusImages = prometheusImages;
        services.k3s = lib.mkIf config.monitoring.prometheus.enable {
          images = builtins.attrValues prometheusImages;
        };
      };
    };
}
