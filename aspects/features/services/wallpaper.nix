{
  modules.features.desktop = { pkgs, ... }: {
    hj.packages = with pkgs; [
      lutgen-studio
      wpgtk
    ];
  };
}
