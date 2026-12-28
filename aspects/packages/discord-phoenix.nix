{
  tack.inputs.nixcord = {
    url = "gh:4evy/nixcord";
    group = "discord";
    type = "flake";
    follows.nixpkgs-packages = "nixpkgs";
    omit_inputs = [ "nixpkgs-ci" ];
  };

  perSystem = { packages', ... }: {
    packages.discord-phoenix = packages'.nixcord.discord-phoenix-sunbird;
  };
}
