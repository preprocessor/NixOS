{
  modules.features.quickshell =
    {
      lib,
      pkgs,
      config,
      wrapPackage,
      ...
    }:
    let
      cfg = config.my.quickshell;
    in
    {
      config = lib.mkIf cfg.enable {
        hj.packages = [ cfg.package ];

        hj.systemd.services.quickshell = {
          enableDefaultPath = false;
          description = "quickshell";
          after = [ "graphical-session.target" ];
          wantedBy = [ "graphical-session.target" ];
          serviceConfig = {
            Type = "simple";
            ExecStart = "${lib.getExe cfg.package}";
            Restart = "on-failure";

            KillSignal = "SIGKILL";
            TimeoutStopSec = 5;
            ExecStartPre = "-${pkgs.procps}/bin/pkill -KILL -f \"cava -p %t/quickshell/hover-\"";

            MemoryHigh = "1536M";
            MemoryMax = "2048M";
          };
        };
      };

      options.my.quickshell = {
        enable = lib.mkEnableOption "quickshell" // {
          default = true;
        };

        package = lib.mkOption {
          default =
            let
              runtimePackages = with pkgs; [
                kdePackages.kdeconnect-kde
                kdePackages.qtmultimedia
                android-tools # adb for phone widget
                qt6.qtquick3d
                imagemagick
                traceroute
                libnotify
                tesseract # used for ocr
                app2unit
                python3
                ddcutil
                scrcpy # phone viewer
                wtype # used for emoji picker
                zbar # used for reading qr
                cava # used for audio visualizer
              ];

              qmlImportPath = lib.makeSearchPath pkgs.kdePackages.qtbase.qtQmlPrefix runtimePackages; # lib/qt-6/qml
              qtPluginPath = lib.makeSearchPath pkgs.kdePackages.qtbase.qtPluginPrefix runtimePackages; # lib/qt-6/plugins
            in
            wrapPackage {
              inherit runtimePackages;
              package = pkgs.quickshell;
              aliases = [ "qs" ];
              env = {
                QT_QPA_PLATFORMTHEME = "gtk3";
                QS_ICON_THEME = config.my.gtk.icons.name;
                QS_DROP_EXPENSIVE_FONTS = "1";
                QML_IMPORT_PATH = qmlImportPath;
                QML2_IMPORT_PATH = qmlImportPath;
                QT_PLUGIN_PATH = qtPluginPath;
                FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.lucide ]; };
              };
            };
        };
      };
    };
}
