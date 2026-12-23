{
  modules.features.comms =
    {
      packages',
      self',
      lib,
      ...
    }:
    {
      hj.packages = [ self'.packages.discord-phoenix ];

      hj.systemd.services.discord-phoenix = {
        description = "discord-phoenix  ";
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe self'.packages.discord-phoenix}";
          Restart = "on-failure";
        };
      };

      hj.xdg.data.files."discord-phoenix/sunbird/plugins/quickcord.wasm".source =
        packages'.quickcord.quickcord-wasm;

      hj.xdg.data.files."discord-phoenix/sunbird/native".source =
        "${packages'.quickcord.quickcord-native}/";

      hj.systemd.services.quickcord = {
        enableDefaultPath = false;
        description = "quickcord";
        after = [ "quickshell.service" ];
        wantedBy = [ "quickshell.service" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe packages'.quickcord.quickcord-bridge}";
          Restart = "on-failure";
        };
      };
    };
}
