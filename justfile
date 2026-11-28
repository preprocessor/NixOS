vim:
  just nvim
nvim:
  nix run .#nixosConfigurations.ramiel.config.my.nixvim.package
tack:
  nix run .#write-tack
cache-status:
  CACHE_URL=${CACHE_URL:-https://cache.wyspr.xyz/main} bash .github/scripts/missing-packages.sh
