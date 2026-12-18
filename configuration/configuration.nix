{ 
  config,
  pkgs,
  lib,
  ...
} @ args: 
let
  installUser = builtins.getEnv "INSTALL_USER";
  dynamicConfig = import ./template.nix {
    inherit lib;
    user        = installUser;
    host        = builtins.getEnv "INSTALL_HOST";
    publickey   = builtins.getEnv "INSTALL_PUBKEY";
  };
in {
  imports = [
    ./hardware-configuration.nix
    ./modules/gnome-background.nix
    dynamicConfig
  ];



  nixpkgs.config.allowInsecurePredicate = p:
    builtins.elem (p.pname or "") [ "broadcom-sta" ];


  #nixpkgs.config.permittedInsecurePackages = [
  #  "broadcom-sta-6.30.223.271-63-7.3.8"
  #];

  nixpkgs.config.allowUnfree = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  boot.extraModprobeConfig = "options kvm-intel nested=Y";
  boot.kernelParams = [ "console=tty0" "console=ttyS0" ];

  hardware.cpu.intel.updateMicrocode = pkgs.stdenv.isx86_64;
  hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;
  services.fwupd.enable = true;

  networking.firewall.logRefusedConnections = false;
  networking.networkmanager.enable = true;

  services.avahi = {
    enable = true;
    ipv4 = true;
    ipv6 = true;
    nssmdns4 = true;
    publish = { enable = true; domain = true; addresses = true; };
  };
  
  boot.tmp.cleanOnBoot = true;


  nix = {
    optimise.automatic = true;
    gc.automatic = true;
    package = pkgs.nixVersions.latest;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };

  environment.systemPackages = with pkgs; [
    git
    wget
    tmux
    unzip
    libvirt
    virt-manager
    gnome-boxes
  ];

  systemd.services."getty@tty1".enable = true;
  systemd.services."autovt@tty1".enable = true;
  services.xserver.displayManager.autoLogin = lib.mkIf (installUser != "") {
    enable = true;
    user   = installUser;
  };
  services.xserver = {
    desktopManager.gnome.enable = true;
    displayManager.gdm.enable = true;
    enable = true;
    libinput.enable = true;
    layout = "se";
    xkbVariant = "";

  };
  console.keyMap = "sv-latin1";


  customization = {
    gnome-background.enable = true;
  };

  hardware.opengl = {
    enable = true;
    driSupport32Bit = true;
  };

  security.sudo.wheelNeedsPassword = false;
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PubkeyAuthentication = true;
    };
  };
  users.mutableUsers = false;
  users.extraUsers.root.password = "*";

  virtualisation.libvirtd.enable = true;
  
}
