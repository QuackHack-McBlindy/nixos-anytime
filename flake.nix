{
  description = "NixOS-anytime is an offline and automatic installer of the users operating system";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = inputs:
    let
      inherit (inputs) nixpkgs self;
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      perSystem = { config, system, pkgs, ... }:
        let
          version = "0.1.0";
        in {
          _module.args.pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };

          packages = {
            default = config.packages.installer-iso;

            installer-iso =
              (self.nixosConfigurations.installer.config.system.build.isoImage)
              // { inherit version; };

            install-demo =
              (pkgs.writeShellScript "install-demo" ''
                set -euo pipefail
                disk=root.img
                if [ ! -f "$disk" ]; then
                  echo "Creating harddisk image root.img"
                  ${pkgs.qemu}/bin/qemu-img create -f qcow2 "$disk" 20G
                fi
                ${pkgs.qemu}/bin/qemu-system-x86_64 \
                  -cpu host -enable-kvm -m 2G \
                  -bios ${pkgs.OVMF.fd}/FV/OVMF.fd \
                  -cdrom ${config.packages.installer-iso}/iso/*.iso \
                  -hda "$disk"
              '')
              // { inherit version; };
          };

          apps = {
            default = {
              type = "app";
              program = "${pkgs.writeShellApplication {
                name = "nixos-anytime";
                runtimeInputs = [ pkgs.bash ];
                text = ''
                  set -euo pipefail
                  export NIXOS_ANYTIME_SELF="${self.outPath}"
                  exec bash ${./build.sh} "$@"
                '';
              }}/bin/nixos-anytime";
            };
          };
        };

      flake = let
        pkgs    = nixpkgs.legacyPackages.x86_64-linux;
        iso     = self.nixosConfigurations.installer.config.system.build.isoImage;
        isoName = self.nixosConfigurations.installer.config.image.fileName;
      in {
        nixosConfigurations.installer = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ ./installer.nix ];
        };

        nixosConfigurations.installed = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit (inputs.self) secrets;
            __impure = true;
          };
          modules = [ ./configuration/configuration.nix ];
        };
      };
    };
}
