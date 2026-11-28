{
  modules.hardware.xyz-vps = {
    # disko sets boot.loader.grub.devices from the EF02 partition.
    boot.loader.grub.enable = true;
    boot.loader.grub.configurationLimit = 10;
  };
}
