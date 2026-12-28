{
  tack.inputs.nixpkgs = {
    url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    group = "nix";
  };

  modules.features.rocm = {
    nixpkgs.config.rocmSupport = true;
  };

  modules.core = { constants, lib, ... }: {
    system.stateVersion = constants.stateVersion;

    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      use-xdg-base-directories = true;
      warn-dirty = false;
      auto-optimise-store = true;
      allow-import-from-derivation = false;

      trusted-users = lib.mkForce [
        "root"
        "@wheel"
      ];

      experimental-features = [
        "pipe-operators"
        "nix-command"
        "flakes"
      ];
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}
