{
  self,
  ...
}:
{
  flake.modules.nixos.vm = {
    imports = [
      self.modules.nixos.vm-hardware
      self.modules.nixos.vm-disk
    ];

    networking.hostName = "nixos-vm";
  };
}
