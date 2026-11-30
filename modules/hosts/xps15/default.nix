{
  self,
  inputs,
  ...
}:
{
  flake.modules.nixos.xps15 = {
    imports = [
      inputs.nixos-hardware.nixosModules.dell-xps-15-7590-nvidia
      self.modules.nixos.xps15-hardware
      self.modules.nixos.xps15-disk
    ];

    networking.hostName = "xps15";
    services.power-profiles-daemon.enable = false;
    services.tlp.enable = true;
  };
}
