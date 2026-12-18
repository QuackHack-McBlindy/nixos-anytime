{ 
  lib,
  user ? "",
  host ? "nixos",
  publickey ? ""
} : let
  enableUser = user != "";
in {
  users = lib.optionalAttrs enableUser {
    users.${user} = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" "kvm" ];
      initialPassword = "";
      openssh.authorizedKeys.keys = lib.optionals (publickey != "") [ publickey ];
    };
  };

  networking.hostName = lib.mkIf (host != "") host;

  warnings = lib.optionals (!enableUser) [
    "INSTALL_USER is empty: no user created. Pass --user or --flake."
    
  ];}
