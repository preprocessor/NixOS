{
  modules = {
    features.desktop = {
      boot = {
        loader.systemd-boot.enable = true;
        loader.timeout = 1;
        kernelParams = [
          "systemd.show_status=auto"
          # Only desktop hosts get a quiet boot; servers keep their boot messages.
          "quiet"
        ];
        loader.efi.canTouchEfiVariables = true;
      };
    };

    host.xyz = { lib, ... }: {
      boot.consoleLogLevel = lib.mkForce 4;

      zramSwap = {
        enable = true;
        memoryPercent = 50;
      };
    };

    core = { scheme, lib, ... }: {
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
        loader.timeout = lib.mkDefault 5;
        kernelParams = [
          "udev.log_level=3"
        ];
      };
    };
  };
}
