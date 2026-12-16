{ 
  config,
  pkgs,
  lib,
  modulesPath,
  ...
} : let
  hostName    = builtins.getEnv "INSTALL_HOST";
  flakeUrl    = builtins.getEnv "INSTALL_FLAKE_URL";
  secretPath  = builtins.getEnv "INSTALL_SECRET_PATH";
  secretFile  = builtins.getEnv "INSTALL_SECRET_FILE";
  secret      = if secretFile != "" then builtins.readFile (/. + secretFile) else "";

  fallbackSystem = import (pkgs.path + "/nixos/lib/eval-config.nix") {
     system = "x86_64-linux";
     modules = [ ./configuration/configuration.nix ];
   };

  userFlake      = if flakeUrl != "" then builtins.getFlake flakeUrl else null;
  evaluatedSystem =
    if userFlake != null
    then userFlake.nixosConfigurations.${hostName}
    else fallbackSystem;

in {
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  isoImage.isoName = lib.mkForce "nixos-auto-installer-${config.system.nixos.label}-${pkgs.stdenv.hostPlatform.system}.iso";
  services.getty.helpLine = ''
     ▄      ▄        █▀▀▀▀█ █▀▀▀▀█     ▄▄▄▄▄▄        ▄▄▄▄▄▄             ▄▄▄▄▄▄▄▄                              ▄▄▄▄▄             ▄      ▄          ▄▄      ▄▄▄▄   ▄▄▄▄▄▄▄▄▄▄▄▄▄▄       █▀▀▀▀█        ▄▄▄   ▄▄               ▄▄▄▄▄▄▄▄     
 ▄▄▀▀▒▄▄    ▓▀▄▄    █░▓▒░█  █░▓▒░▓     ██▓▒░▓    ▄▄▀▀▒▓███▒▀▀▄▄     ▄▀▀▀▒▓████▓▒▀▀▄▄                      ▄▄▀▀▒▓███▀▀▄▄     ▄▄▀▀▒▄▄    ▓▀▄▄      █▒░█    ███▓▒▓  █░░░▒▓██▓▒░░▒▒▀▀▀▄  █░▓▒░█     ▄▄▀▀▒▓ ▀▄▀██▀▀▄▄       ▄▄▀▀▒▓████▓▒▀▀▀▄▄
█▓▒▓▒▒░░▀▄  ▒▓▒░█   █░▒▓▒▓  █░▒▓▒▒     ▓▒▓░░▒   █░▒▓▒░▄▄▄▄░▒▓▒░█   █ ░▒▒░▄▄▄▄▄▄░▒▓▒░█                    █░▒▓▒░▄▄▄ ░░▒▓█   █▓▒▓▒▒░░▀▄  ▒▓▒░█    █▒▓▒▒▒    █▒▓░░▒ ▀▀▀▀▀▄▓█░▒▓▒░░▒▒░░  █░▒▓▒▓    █░▒▓▒░▄▄  ▄▄ ░░▒▓█     █░▒▓▒░▄▄▄▄▄▄░▒▒░░ 
█▓▒▒░ ■─ ▀▄ ░░▒▒░█ █░░▒▒▒   █░░▒▒░    ▄▀░▒▓░░  █░▒▒░▄▀    ▀▄░▒▒░█  █ █▓░█      ▀▄▄▄▄▀       ▄▄▄▄▄▄▄▄    █░▒▒░▄▀   ▀▄  ▒▓█  █▓▒▒░ ■─ ▀▄ ░░▒▒░█  █▒▓▒░░     ▀▄░▒▓░      █▒░▒▒░▄▀▀▀▀▀▀ █░░▒▒▒    █░▒▒░▄▀ █  ▒ ▀▄  ▒▓█   █░▒▒░▄▀      ▀▀▀▒  
█▓▒░ █▄    ▀░░▒░░░ █░░░ ░    ▀▄░░ ▀▄▄▄▀░░▒░▓  █ ░░ ▄▀      ▀▄ ░░ █  █ ▓▒░▀▀▄▄▄▄▄▄      ▄▄▀▀▀▒▓████▓▒█▀ █ ░░ ▄▀     ▀▄  ▒░▓ █▓▒░ █▄    ▀░░▒░░░   █░ ░▀▄▄    █ ░▒█      █░░░  █       █░░░ ░   █ ░░ ▄▀  █  ░  ▀▄  ▒░▓ █ ░░  ▀▀▀▀▄         
█░░  ▓ ▀▄     ░░░▒ █  ░ █      █       ░░░▓   █    █        █    █   ▀▄▄▄█▓▒░  ░░▀▀▄    █░▒▒░▄▄▄▄▄▄▄▀  █  ░ ▓    ▄▄▄▒  ░ ▒ █░░  ▓ ▀▄     ░░░▒    █░ ░  ▀▀▄▄▀  ░█      █░    █       █  ░ █   █  ░ ▓   ▀▄ ▓   ▒  ░ ▒ █      ■   █        
▄░   ▒   ▀▄     ░▓ ▄ ░░ ▒    ▄▀░   ▄▄   ░░    ▄    ▀▄      ▄▀    █       ▀▀▀▀▀▀▀▄░ ░▀▄   █▀▀▀          ▄ ░░ ▒  ▄▀        ░ ▄░   ▒   ▀▄     ░▓     ▀▀▄▄         █      ▄ ■   █       ▄ ░░ ▒   ▄ ░░ ▒     ▀░   █    ░ ▄     ▄▀▀▀▀         
█    ░     ▀▄    █  ▒ ░  █  ▒ ░  ▄▀  █ ■· █    ▀    ▀▄    ▄▀    █   ▄▀▀▀█      ▄▀    ▄                 ▒ ░  ░ ▀▀▀▀▀▀▒ ■· █ █    ░     ▀▄    █ ▄▄▄▄▄   ▀▀▀▀▄ ■· █      █ ·   █        ▒ ░  █  ▒ ░  ░          ▒ ■· █  ▀    ▀▄      ▄▀▀▀▄ 
█    ▓      ▒    █   ░■-  ▒ ░■-  ▒    ░    █    █     ▀▀▀▀     █   █ ░   ▀▀▀▀▀▀     █                  ░■-  █       ░    █ █    ▓      ▒    █ █■- ░▒     ▄▀    █      █     █         ░■-  ▒ ░■-  █          ░    █   █     ▀▀▀▀▀▀     ▒
▀▄▄  ▒      ░ ▄▄▀    █    ░ █    ░    ▒     █    ▀▀▄▄■·-  ■▄▄▀▀    ▀▀▄▄▄     -·■▄▄▀▀                   █    █       █    █ ▀▄▄  ▒      ░ ▄▄▀  ▀▄    ▀▀▀▀▀     ▄▀      █    ▄█         █    ░ █    █          █    █    ▀▀▄▄■·-     ▄▄▄▀▀
   ▀▀       ▀▀       ▀▀▀▀▀▀ ▀▀▀▀▀▀    ▀▀▀▀▀▀▀        ▀▀▀▀▀▀             ▀▀▀▀▀▀▀▀                       ▀▀▀▀▀▀       ▀▀▀▀▀▀    ▀▀       ▀▀       ▀▀▄▄▄▄▄▄▄▄▄▄▀▀        ▀▀▀▀▀           ▀▀▀▀▀▀ ▀▀▀▀▀▀          ▀▀▀▀▀▀        ▀▀▀▀▀▀▀▀     
  '';

  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;

  services.journald.settings.Journal = {
    ForwardToConsole = true;
    TTYPath = "/dev/tty1";
  };

  nix.settings.substituters = lib.mkForce [];

  systemd.services.install = {
    description = "Bootstrap a NixOS installation";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "polkit.service" ];
    path = [ "/run/current-system/sw/" ];
    script = with pkgs; ''
      # this is just for debugging purposes, can be removed when it all works
      echo 'journalctl -fb -n100 -uinstall' >> ~nixos/.bash_history

      set -euxo pipefail

      wait-for() {
        for _ in seq 10; do
          if $@; then
            break
          fi
          sleep 1
        done
      }

      dev=/dev/sda
      [ -b /dev/nvme0n1 ] && dev=/dev/nvme0n1
      [ -b /dev/vda ] && dev=/dev/vda

      # the cryptic type stands for "EFI system partition"
      ${utillinux}/bin/sfdisk --wipe=always "$dev" <<-END
        label: gpt

        name=BOOT, size=512MiB, type=C12A7328-F81F-11D2-BA4B-00A0C93EC93B
        name=SWAP, size=8GiB, type=0657FD6D-A4AB-43C4-84E5-0933C84B4F4F
        name=NIXOS
      END

      sync

      wait-for [ -b /dev/disk/by-partlabel/BOOT ]
      wait-for mkfs.fat -F 32 -n boot /dev/disk/by-partlabel/BOOT

      wait-for [ -b /dev/disk/by-partlabel/SWAP ]
      wait-for mkswap -L swap /dev/disk/by-partlabel/SWAP


      wait-for [ -b /dev/disk/by-partlabel/NIXOS ]
      mkfs.ext4 -L nixos /dev/disk/by-partlabel/NIXOS

      sync
      wait-for [ -b /dev/disk/by-label/swap ]
      swapon /dev/disk/by-label/swap

      wait-for [ -b /dev/disk/by-label/nixos ]
      mount /dev/disk/by-label/nixos /mnt

      mkdir /mnt/boot
      wait-for mount /dev/disk/by-label/boot /mnt/boot

      mkdir -p /mnt/etc/nixos
      ${if flakeUrl != "" then ''
        cp -r ${userFlake.outPath}/* /mnt/etc/nixos/
      '' else ''
        cp -r ${./configuration}/* /mnt/etc/nixos/
      ''}
      chmod -R 755 /mnt/etc/nixos

      ${lib.optionalString (secret != "") ''
        umask 077
        mkdir -p "$(dirname /mnt${secretPath})"
        printf '%s' ${lib.escapeShellArg secret} > /mnt${secretPath}
        chmod 600 /mnt${secretPath}
      ''}

      # add parameters so that nix does not try to contact a cache as we expect
      # to be offline anyway
      ${config.system.build.nixos-install}/bin/nixos-install \
        --system ${evaluatedSystem.config.system.build.toplevel} \
        --no-root-passwd \
        --cores 0


      echo 'Done. Shutting off.'
      ${systemd}/bin/systemctl poweroff
    '';
    environment = config.nix.envVars // {
      inherit (config.environment.sessionVariables) NIX_PATH;
      HOME = "/root";
    };
    serviceConfig = {
      Type = "oneshot";
    };
  };

}
