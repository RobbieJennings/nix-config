{
  flake.modules.nixos.cert-manager-images =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      certManagerImages = {
        controllerImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/jetstack/cert-manager-controller";
          imageDigest = "sha256:cf1702d844d598bb53e8a4dd4effe4f841b3794859283f82fb8f450dd0e46802";
          hash = "sha256-VQ/IPqTYKRvt36NUlLZ1w6cdXht2R6O6P54MlmA7+Zw=";
          finalImageTag = "v1.22.0";
          arch = "amd64";
        };
        webhookImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/jetstack/cert-manager-webhook";
          imageDigest = "sha256:22153db422d5069ee492b77d62891e4b8b9ab9dd11f18eaee0ff24d4af89ee5b";
          hash = "sha256-u6JW2gHtAxaaT7rgy8l4oYIHg1SUpVKFIwXiYkXYw88=";
          finalImageTag = "v1.22.0";
          arch = "amd64";
        };
        cainjectorImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/jetstack/cert-manager-cainjector";
          imageDigest = "sha256:bdadc8b553f396f148ad62586b573f8faf47a1e4fc4891114374e1ac387aa7ca";
          hash = "sha256-cyYTl30sCmplEZzoKLKAGoWT2YR0finhJ7z6rmQ3cgg=";
          finalImageTag = "v1.22.0";
          arch = "amd64";
        };
        startupapicheckImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/jetstack/cert-manager-startupapicheck";
          imageDigest = "sha256:311055fc234654f6a1fa2d2ab3056e4e50c78bd5bad8874122da53ff19cb151b";
          hash = "sha256-Q+U6GrY1xNrv47LDctNFiL7lroqs94dmR/BISHA7Bqc=";
          finalImageTag = "v1.22.0";
          arch = "amd64";
        };
        acmesolverImage = pkgs.dockerTools.pullImage {
          imageName = "quay.io/jetstack/cert-manager-acmesolver";
          imageDigest = "sha256:e2ee200a9dbff9adc03965c64177513412deae42f7a5b838f75567b58c5b9cbb";
          hash = "sha256-Ycthe6008IXAIQwftmCthjvlUrjKswL0rK61xxxqnuY=";
          finalImageTag = "v1.22.0";
          arch = "amd64";
        };
      };
    in
    {
      config = {
        _module.args.certManagerImages = certManagerImages;
        services.k3s = lib.mkIf config.cert-manager.enable {
          images = builtins.attrValues certManagerImages;
        };
      };
    };
}
