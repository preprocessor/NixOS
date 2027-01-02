{
  tack.inputs = {
    nixcord = {
      url = "gh:4evy/nixcord";
      group = "discord";
      type = "flake";
      follows.nixpkgs-packages = "nixpkgs";
      omit_inputs = [ "nixpkgs-ci" ];
    };
    sunbird = {
      url = "gh:sunbird-tools/sunbird/c165a6e86cfc09f3a0b9dd24f4bd745e2e7bb757";
      type = "fetch";
      group = "discord";
      frozen = true;
    };
  };

  perSystem =
    {
      inputs,
      self',
      meta,
      pkgs,
      lib,
      ...
    }:
    let
      appId = "com.discord.libdiscord";

      sunbirdRev = meta.sunbird.rev or "unknown";
      sunbirdVersion = "0.8.9-unstable-${lib.substring 0 9 sunbirdRev}";
      sunbirdRuntimeVersion = lib.strings.removeSuffix "\n" (
        builtins.readFile (inputs.nixcord.outPath + "/pkgs/sunbird/runtime-version")
      );

      sunbirdLock = lib.trivial.importJSON (inputs.sunbird + "/web/discord.json");
      phoenixSource = sunbirdLock.distros.linux-x86_64;

      probePython = pkgs.python3.withPackages (ps: [ ps.pyelftools ]);

      probedLibs = {
        "libnss3.so" = pkgs.nss;
        "libnspr4.so" = pkgs.nspr;
        "libatk-bridge-2.0.so.0" = pkgs.at-spi2-core;
        "libcups.so.2" = pkgs.cups.lib;
        "libgbm.so.1" = pkgs.libgbm;
        "libgstreamer-1.0.so.0" = pkgs.gst_all_1.gstreamer;
        "libgstapp-1.0.so.0" = pkgs.gst_all_1.gst-plugins-base;
        "libva.so.2" = pkgs.libva;
        "libva-drm.so.2" = pkgs.libva;
        "libpipewire-0.3.so.0" = pkgs.pipewire;
        "libEGL.so.1" = pkgs.libglvnd;
      };

      probeDir = pkgs.linkFarm "phoenix-probe-libs" (
        lib.attrsets.mapAttrsToList (name: pkg: {
          inherit name;
          path = "${lib.attrsets.getLib pkg}/lib/${name}";
        }) probedLibs
      );

      gstInputs = with pkgs.gst_all_1; [
        gstreamer.out
        gst-plugins-base
        gst-plugins-good
        gst-plugins-bad
        gst-libav
      ];

      runtimeLibs =
        with pkgs;
        [
          alsa-lib
          atk
          at-spi2-atk
          at-spi2-core
          cairo
          expat
          fontconfig
          gdk-pixbuf
          glib
          glib-networking
          gsettings-desktop-schemas
          gtk3
          gtk4
          cups
          dbus.lib
          krb5.lib
          shared-mime-info
          speechd-minimal
          stdenv.cc.cc.lib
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
        ]
        ++ gstInputs;

      dlopenLibs = with pkgs; [
        curl
        fontconfig
        gdk-pixbuf
        glib
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        gst_all_1.gst-plugins-bad
        gtk3
        gtk4
        krb5.lib
        libglvnd
        libpulseaudio
        libva
        libxcb
        libxcursor
        pciutils
        pipewire
        speechd-minimal
        vulkan-loader
        wayland
      ];

      runtimeTools = with pkgs; [
        xdg-utils
        zenity
      ];

      trayPython = pkgs.stdenvNoCC.mkDerivation {
        name = "sunbird-tray-python";
        dontUnpack = true;
        nativeBuildInputs = with pkgs; [
          gobject-introspection
          makeWrapper
          wrapGAppsHook3
        ];
        buildInputs = with pkgs; [
          gtk3
          libayatana-appindicator
        ];
        dontWrapGApps = true;
        installPhase = ''mkdir -p "$out/bin"'';
        # Python -I locates gi relative to argv[0], not a wrapped symlink
        preFixup = ''
          makeWrapper ${(pkgs.python3.withPackages (ps: [ ps.pygobject3 ])).interpreter} \
            "$out/bin/python3" "''${gappsWrapperArgs[@]}"
        '';
      };

      iconArchive = pkgs.fetchurl {
        name = "discord-phoenix-2.0.2-aarch64-linux.distro";
        url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/arm64/2.0.2/full.distro";
        hash = "sha256-htCvM/ne+qri4wRQte3HUY4mwcdPP+3yjQUf9ZhGxAM=";
      };

      icons = pkgs.runCommand "discord-phoenix-icons" { nativeBuildInputs = [ pkgs.brotli ]; } ''
        mkdir -p "$out"
        brotli -dc ${iconArchive} | tar -xf - --strip-components=1 -C "$out" files/share/icons
      '';

      desktopItem = pkgs.makeDesktopItem {
        name = appId;
        desktopName = "Discord Phoenix";
        exec = "discord-phoenix %u";
        genericName = "Instant Messenger";
        icon = appId;
        mimeTypes = [ "x-scheme-handler/discord" ];
        startupWMClass = appId;
        categories = [
          "Network"
          "InstantMessaging"
        ];
      };
    in
    {
      legacyPackages.sunbird = pkgs.rustPlatform.buildRustPackage (_finalAttrs: {
        pname = "sunbird";
        version = sunbirdVersion;
        src = inputs.sunbird;
        cargoHash = "sha256-xyyBJtADlLN3SOxr04R6a+hUcJcqb8/UiV9dGGino/M=";
        patches = [ (inputs.nixcord.outPath + "/pkgs/sunbird/external-launcher.patch") ];
        patchFlags = [
          "-p1"
          "--fuzz=0"
        ];
        nativeBuildInputs = with pkgs; [
          clang
          pkg-config
          patchelf
        ];
        buildInputs = [ pkgs.sqlite ];
        env.SUNBIRD_VERSION = sunbirdRuntimeVersion;
        cargoBuildFlags = [
          "--locked"
          "-p"
          "phoenix-loader"
          "--lib"
        ];
        doCheck = false;

        installPhase = ''
          runHook preInstall
          install -Dm755 target/${pkgs.stdenv.hostPlatform.rust.rustcTarget}/release/libphoenix${pkgs.stdenv.hostPlatform.extensions.sharedLibrary} \
            -t "$out/lib"
          runHook postInstall
        '';

        postFixup = ''
          # Sunbird calls dlopen from libphoenix, so the host's RUNPATH is not enough
          patchelf --add-rpath "${
            pkgs.lib.makeLibraryPath [
              pkgs.curl
              pkgs.fontconfig
              pkgs.glib
              pkgs.gst_all_1.gstreamer
              pkgs.libxcb
              pkgs.wayland
            ]
          }" "$out/lib/libphoenix.so"
        '';

        meta = {
          description = "Plugin runtime for Discord Phoenix";
          homepage = "https://github.com/sunbird-tools/sunbird";
          license = lib.licenses.eupl12;
          platforms = lib.platforms.linux;
        };
      });

      packages.discord-phoenix = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "discord-phoenix";
        inherit (phoenixSource) version;
        src = pkgs.fetchurl {
          inherit (phoenixSource) url;
          hash = "sha256:${phoenixSource.sha256}";
        };

        meta.mainProgram = finalAttrs.pname;

        strictDeps = true;
        dontUnpack = true;
        dontStrip = true;
        dontWrapGApps = true;

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          brotli
          makeShellWrapper
          patchelf
          wrapGAppsHook3
        ];

        buildInputs = runtimeLibs;
        autoPatchelfFlags = [ "--preserve-origin" ];
        appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") dlopenLibs ++ [
          "${pkgs.addDriverRunpath.driverLink}/lib"
        ];

        preFixup = ''
          patchLibraryProbe() {
            local host="$out/opt/discord-phoenix/bin/discord-phoenix"
            if [[ -L "$host" ]]; then
              host="$out/opt/discord-phoenix/bin/$(readlink "$host")"
            fi
            for library in ${probeDir}/*; do
              test -f "$library" || { echo "Missing Phoenix library: $library" >&2; return 1; }
            done
            patchelf --add-rpath ${probeDir} "$host"
            ${probePython.interpreter} ${inputs.nixcord.outPath}/pkgs/discord/phoenix/linux/patch-probe.py "$host" ${probeDir}
          }
          postFixupHooks+=(patchLibraryProbe)

          host="$out/opt/discord-phoenix/bin/discord-phoenix"
          makeShellWrapper "$host" "$out/bin/${finalAttrs.pname}" \
            --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath runtimeLibs}" \
            --prefix LD_LIBRARY_PATH : "${pkgs.addDriverRunpath.driverLink}/lib" \
            --prefix LD_PRELOAD : "${self'.legacyPackages.sunbird}/lib/libphoenix.so" \
            --set SUNBIRD "$out/bin/${finalAttrs.pname}" \
            --set SUNBIRD_TRAY_PYTHON ${trayPython}/bin/python3 \
            "''${gappsWrapperArgs[@]}" \
            --suffix XDG_DATA_DIRS : ${pkgs.shared-mime-info}/share \
            --suffix PATH : ${pkgs.lib.makeBinPath runtimeTools} \
            --run '
              if [[ -d ${pkgs.addDriverRunpath.driverLink}/share ]]; then
                export XDG_DATA_DIRS=${pkgs.addDriverRunpath.driverLink}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}
              fi

              if [[ -d ${pkgs.addDriverRunpath.driverLink}/share/vulkan/icd.d ]]; then
                if [[ ! -v VK_DRIVER_FILES && ! -v VK_ICD_FILENAMES && ! -v VK_ADD_DRIVER_FILES ]]; then
                  export VK_ADD_DRIVER_FILES=${pkgs.addDriverRunpath.driverLink}/share/vulkan/icd.d
                fi
              elif [[ ! -v VK_DRIVER_FILES && ! -v VK_ICD_FILENAMES && ! -v VK_ADD_DRIVER_FILES ]]; then
                export VK_DRIVER_FILES=${pkgs.mesa}/share/vulkan/icd.d
                if [[ ! -v VK_IMPLICIT_LAYER_PATH && ! -v VK_ADD_IMPLICIT_LAYER_PATH ]]; then
                  export VK_ADD_IMPLICIT_LAYER_PATH=${pkgs.mesa}/share/vulkan/implicit_layer.d
                fi
              fi

              if [[ -d ${pkgs.addDriverRunpath.driverLink}/share/glvnd/egl_vendor.d ]]; then
                if [[ ! -v __EGL_VENDOR_LIBRARY_DIRS && ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
                  export __EGL_VENDOR_LIBRARY_DIRS=${pkgs.addDriverRunpath.driverLink}/share/glvnd/egl_vendor.d
                fi
              elif [[ ! -v __EGL_VENDOR_LIBRARY_DIRS && ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
                export __EGL_VENDOR_LIBRARY_DIRS=${pkgs.mesa}/share/glvnd/egl_vendor.d
              fi

              if [[ ! -d ${pkgs.addDriverRunpath.driverLink}/lib/gbm && ! -v GBM_BACKENDS_PATH ]]; then
                export GBM_BACKENDS_PATH=${pkgs.mesa}/lib/gbm
              fi

              if [[ -d ${pkgs.addDriverRunpath.driverLink}/lib/dri ]]; then
                if [[ ! -v LIBVA_DRIVERS_PATH ]]; then
                  export LIBVA_DRIVERS_PATH=${pkgs.addDriverRunpath.driverLink}/lib/dri
                fi
              elif [[ ! -v LIBVA_DRIVERS_PATH ]]; then
                export LIBVA_DRIVERS_PATH=${pkgs.mesa}/lib/dri:/usr/lib/dri:/usr/lib64/dri:/usr/lib/${pkgs.stdenvNoCC.hostPlatform.parsed.cpu.name}-linux-gnu/dri
              fi
            ';
        '';

        installPhase = ''
          mkdir -p "$out/opt/discord-phoenix" "$out/bin" "$out/share"
          brotli -d < "$src" | tar xf - --strip-components=1 -C "$out/opt/discord-phoenix" files
          chmod -R u+w "$out/opt/discord-phoenix"

          host="$out/opt/discord-phoenix/bin/discord-phoenix"
          if [[ ! -x "$host" ]]; then
            fallback="$out/opt/discord-phoenix/bin/DiscordDevelopment"
            if [[ ! -x "$fallback" ]]; then
              echo "Phoenix payload has no executable host in bin/" >&2
              exit 1
            fi
            ln -s DiscordDevelopment "$host"
          fi

          # The helper clears its environment and dlopens OpenH264 by fd,
          # so it must load the codec's C++ runtime at startup.
          helper="$out/opt/discord-phoenix/lib/discord-phoenix/discord-openh264-helper"
          if [[ -x "$helper" ]]; then
            patchelf --add-needed libstdc++.so.6 "$helper"
          fi

          if [[ -d "$out/opt/discord-phoenix/share/doc" ]]; then
            ln -s "$out/opt/discord-phoenix/share/doc" "$out/share/doc"
          fi
          ln -s ${icons}/share/icons "$out/share/icons"
          ln -s ${desktopItem}/share/applications "$out/share/applications"
        '';
      });
    };
}
