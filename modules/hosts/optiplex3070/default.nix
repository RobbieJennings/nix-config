{
  self,
  inputs,
  ...
}:
{
  flake.modules.nixos.optiplex3070 = {
    imports = [
      inputs.nixos-hardware.nixosModules.common-cpu-intel
      inputs.nixos-hardware.nixosModules.common-pc
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      self.modules.nixos.optiplex3070-hardware
      self.modules.nixos.optiplex3070-disk
    ];

    networking.hostName = "optiplex3070";
  };
}
