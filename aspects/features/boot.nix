{
  modules = {
    features.desktop = {
      boot = {
        loader.systemd-boot.enable = true;
        kernelParams = [
          "systemd.show_status=auto"
          "quiet"
        ];
        loader.efi.canTouchEfiVariables = true;
      };
    };

    hardware.xyz-vps = {
      # disko sets boot.loader.grub.devices from the EF02 partition.
      boot.loader.grub.enable = true;
      boot.loader.grub.configurationLimit = 10;
    };

    host.xyz = { lib, ... }: {
      boot.consoleLogLevel = lib.mkForce 4;

      zramSwap = {
        enable = true;
        memoryPercent = 50;
      };
    };

    core = { scheme, ... }: {
      console.colors = with scheme.noHashtag; [
        base00
        red
        green
        yellow
        blue
        magenta
        cyan
        base05
        base03
        red
        green
        yellow
        blue
        magenta
        cyan
        base07
      ];

      boot = {
        consoleLogLevel = 3;
        loader.timeout = 5;
        kernelParams = [
          "udev.log_level=3"
        ];
      };
    };
  };
}
