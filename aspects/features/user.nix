{
  modules.core =
    { constants, config, ... }:
    let
      inherit (constants) username;
    in
    {
      users.mutableUsers = false;

      # The sops age key lives under /home, so it must be mounted before
      # activation decrypts secrets (neededForUsers) and applies the password hash.
      fileSystems."/home".neededForBoot = true;

      users.users.${username} = {
        description = username;
        isNormalUser = true;
        hashedPasswordFile = config.sops.secrets.user_password.path;
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };
    };
}
