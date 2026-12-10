{
  tack.inputs = {
    discord-phoenix = {
      url = "https://dl.redeem.saarland/desktop/gd033504/discord-phoenix-linux-x64.AppImage";
      frozen = true;
      type = "fixed";
      group = "discord";
    };
    sunbird = {
      url = "https://assets.sunbird.tools/plugins/libphoenix-linux-x86_64.so";
      frozen = true;
      type = "fixed";
      group = "discord";
    };
  };

  perSystem =
    {
      pkgs,
      inputs,
      self',
      ...
    }:
    {
      remotePackages.discord-phoenix = pkgs.appimageTools.wrapType2 {
        pname = "discord-phoenix";
        version = "1.0";
        src = inputs.discord-phoenix;

        extraPkgs = pkgs: [ pkgs.libva ];

        profile = ''
          export LD_PRELOAD="${inputs.sunbird}"''${LD_PRELOAD:+:$LD_PRELOAD}
        '';

        extraInstallCommands = # bash
          ''
            contents=${
              pkgs.appimageTools.extract {
                pname = "discord-phoenix";
                version = "1.0";
                src = inputs.discord-phoenix;
              }
            }
            cp -r "$contents/usr/share" $out/share
            substituteInPlace $out/share/applications/com.discord.libdiscord.desktop \
              --replace-quiet 'Exec=AppRun' 'Exec=discord-phoenix'
          '';
      };
    };
}
