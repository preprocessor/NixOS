{
  modules.features.hyprland = { self', ... }: {
    hj.packages = [ self'.packages.hyprprop ];
  };
}
