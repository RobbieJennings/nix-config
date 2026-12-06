{
  self,
  inputs,
  ...
}:
{
  flake.modules.nixos.xps15 =
    {
      config,
      lib,
      ...
    }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.dell-xps-15-7590-nvidia
        self.modules.nixos.xps15-hardware
        self.modules.nixos.xps15-disk
      ];

      networking.hostName = "xps15";
      services.power-profiles-daemon.enable = false;
      services.tlp.enable = true;

      virtualisation.kvmgt = lib.mkIf config.virtualisation.enable {
        enable = true;
        vgpus = {
          "i915-GVTg_V5_4" = {
            uuid = [ "9cfc8262-f1a1-11f1-8227-c70e585c1bd4" ];
          };
        };
      };
    };
}
