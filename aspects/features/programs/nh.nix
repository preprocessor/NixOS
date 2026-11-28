{
  modules.core = {
    programs.nh = {
      enable = true;
      clean = {
        # Nix GC is configured once in system.nix (nix.gc); running nh's
        # cleaner too would create a second GC timer and an evaluation warning.
        enable = false;
        extraArgs = "--keep-since 5d --keep 5";
      };
    };
  };

  modules.host.ramiel = {
    programs.nh.flake = "$HOME/Configuration/NixOS"; # sets NH_FLAKE variable for you
  };
}
