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

      hj.xdg.data.files."discord-phoenix/sunbird/plugins/quickcord.wasm".source =
        packages'.quickcord.quickcord-plugin;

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
