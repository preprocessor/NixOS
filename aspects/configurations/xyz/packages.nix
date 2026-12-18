{
  modules.host.xyz =
    { config, pkgs, ... }:
    {
      # CLI packages that go with the server services. Kept host-scoped so a
      # host opts into the tools it wants; the reusable `server` feature is
      # responsible for the services themselves.
      environment.systemPackages = [
        pkgs.attic-client
        config.services.forgejo.package
      ];
    };
}
