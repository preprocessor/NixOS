{
  modules.features.gaming =
    { pkgs, ... }:
    {
      my.hyprland.startup = [
        ''hl.exec_cmd("steam", { workspace = "5 silent" })''
        ''hl.exec_cmd("xdg-open steam://open/friends", { workspace = "5 silent" })''
      ];

      hardware.steam-hardware.enable = true; # controller / Steam Deck input udev rules

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        # Defaults to system fonts, its instead set to a specific list to avoid rebuilding the derivation upon font changes
        fontPackages = with pkgs; [
          noto-fonts-color-emoji
          noto-fonts-cjk-sans
          noto-fonts
        ];
        # extraPackages = [ pkgs.latencyflex-vulkan ];
        # extraCompatPackages =  [ pkgs.steamtinkerlaunch ];
        # package = pkgs.steam.override {
        #   # extraPkgs = _: [ pkgs.modengine3 ];
        #   extraEnv = {
        #     STEAM_EXTRA_COMPAT_TOOLS_PATHS = lib.join ":" [
        #       "\${HOME}/.steam/root/compatibilitytools.d"
        #     ];
        #   };
        # };
      };
    };
}
