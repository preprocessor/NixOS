{
  modules.features.godot = { pkgs, ... }: {
    hj.packages = with pkgs; [
      godot
      godot-export-templates-bin
    ];
  };
}
