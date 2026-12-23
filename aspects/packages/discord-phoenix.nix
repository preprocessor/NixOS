{
  tack.inputs =
    {
      discord-phoenix = {
        url = "https://stable.dl2.discordapp.net/distro/phoenix/stable/linux/x64/{version}/full.distro";
        tag = "x64/{version}/full.distro";
        tags_from = "https://updates.discord.com/distributions/phoenix/manifests/latest?channel=stable&platform=linux&arch=x64";
      };
      sunbird-so = {
        url = "https://github.com/sunbird-tools/sunbird/releases/download/{tag}/libphoenix-linux-x86_64.so";
        tag = "v{version}";
      };
      quickcord = {
        url = "xyz:quickcord";
        type = "flake";
      };
    }
    |> builtins.mapAttrs (
      _: value:
      {
        group = "discord";
        type = "fixed";
      }
      // value
    );

  perSystem = { inputs, pkgs, ... }: {
    packages.discord-phoenix = pkgs.stdenv.mkDerivation (finalAttrs: {
      pname = "discord-phoenix";
      version = "latest";
      src = inputs.discord-phoenix;

      meta.mainProgram = finalAttrs.pname;

      nativeBuildInputs = with pkgs; [
        brotli
        autoPatchelfHook
        makeWrapper
      ];

      buildInputs = with pkgs; [
        alsa-lib
        atk
        at-spi2-atk
        at-spi2-core
        cairo
        expat
        fontconfig
        gdk-pixbuf
        glib
        cups
        libgbm
        libglvnd
        libpulseaudio
        libva
        vulkan-loader
        libx11
        libxcb
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        nspr
        nss
        pango
        pciutils
        pipewire
        systemdLibs
        wayland
        curl

        #video playback
        gst_all_1.gstreamer.out
        gst_all_1.gst-plugins-base
        gst_all_1.gst-plugins-good
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-libav

      ];

      runtimeDependencies = [ pkgs.stdenv.cc.cc.lib ];

      dontUnpack = true;
      dontStrip = true;

      installPhase = # bash
        ''
          mkdir -p $out/opt/discord-phoenix $out/bin
          brotli -d < $src | tar xf - --strip-components=1 -C $out/opt/discord-phoenix files
          chmod +x $out/opt/discord-phoenix/bin/discord-phoenix

          makeWrapper $out/opt/discord-phoenix/bin/discord-phoenix $out/bin/discord-phoenix \
            --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath finalAttrs.buildInputs} \
            --prefix LD_LIBRARY_PATH : ${pkgs.addDriverRunpath.driverLink}/lib \
            --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${pkgs.lib.makeSearchPath "lib/gstreamer-1.0" finalAttrs.buildInputs} \
            --prefix XDG_DATA_DIRS : ${pkgs.addDriverRunpath.driverLink}/share \
            --set LD_PRELOAD "${inputs.sunbird-so}" \
            --suffix VK_ADD_DRIVER_FILES : ${pkgs.addDriverRunpath.driverLink}/share/vulkan/icd.d

          ln -s $out/opt/discord-phoenix/share $out/share
        '';
    });
  };
}
