{
  modules.core = { constants, ... }: {
    nix.settings = {
      extra-substituters = [ constants.cacheUrl ];
      extra-trusted-public-keys = [ constants.cacheKey ];
    };
  };
}
