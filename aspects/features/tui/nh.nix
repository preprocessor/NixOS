{
  modules.core = {
    programs.nh = {
      enable = true;
      clean = {
        # nix.gc in system.nix owns store cleanup. Enabling nh's cleaner too
        # triggers a nixpkgs evaluation warning about duplicate GC timers; it
        # does not block the build. Tradeoff: nix.gc does not prune direnv
        # gc-roots, so those can accumulate until removed manually or with
        # `nh clean`/`direnv prune`. Re-enable nh.clean only if its direnv
        # root cleanup is wanted and nix.gc is disabled.
        enable = false;
      };
    };
  };

  modules.host.ramiel =
    { constants, ... }:
    {
      programs.nh.flake = constants.cfgdir; # sets NH_FLAKE variable for you
    };
}
