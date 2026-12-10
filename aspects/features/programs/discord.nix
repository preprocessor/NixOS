{
  modules.features.comms =
    { self', ... }:
    {
      hj.packages = [ self'.packages.discord-phoenix ];
    };
}
