<div align="center">

<img src="logo.png" alt="Logo" width="240">
<br>


![License](https://img.shields.io/badge/license-MIT-black?style=flat-square&logo=opensourceinitiative&logoColor=white)
![NixOS](https://img.shields.io/badge/NixOS-27.05-5277C3?style=flat-square&logo=nixos&logoColor=white)

[![GitHub Sponsors](.github/sponsor.svg)](https://github.com/sponsors/QuackHack-McBlindy)
[![Buy Me a Coffee](.github/sponsor_coffee.svg)](https://buymeacoffee.com/quackhackmcblindy)


</div>


# **Offline & Automatic NixOS Installation for Your Flake via USB**

NixOS-anytime provides a flake that builds a completely offline ISO installer for a user provided flake.<br>
No need for a monitor or keyboard to be plugged in.<br>
If a flake path is not provided the built ISO will automatically install a minimal NixOS system with GNOME.<br>

It will format and partition your hosts disk as ext4 and 8GB swap. <br>


## **Prerequires**

The user provided flake must have the following in it's hosts `configuration.nix`:<br>

```nix
{
  fileSystems."/boot" = {
    device    = "/dev/disk/by-label/boot";
    fsType    = "vfat";
  };

  fileSystems."/" = {
    device    = "/dev/disk/by-label/nixos";
    fsType    = "ext4";
  };

  swapDevices = [{ device = "/dev/disk/by-label/swap"; }];

  system.stateVersion = "27.05";
}  
```


## **Quick Start**

> [!WARNING]
> __The USB will remove everything currently on disk!__ <br>


**1: Clone this repository**<br>

```bash
git clone https://github.com/quackhack-mcblindy/nixos-anytime.git
cd nixos-anytime  
```


**2: Build the installer**<br>

```bash
sudo bash build.sh \
  --user "username" \                          # username on machine
  --host "hostname" \                          # machine to install
  --flake "github:user/repo" \                 # your flake github repo
  --secret-path "/var/lib/sops-nix/keys.txt" \ # location to store the secret key file 
  --secret-file "/var/lib/sops-nix/keys.txt"   # key used for secrets
``` 

**3: Pre-flash check**<br>

Ensure that your built ISO version match your hosts `system.stateVersion`, if it does not you must update it inside your flake and rebuild the ISO.<br>
The ISO version is in the filename.<br>

Run:<br>

```bash
ls result/iso
```

**4: Flash to USB**<br>

```bash
# dd result to flash drive (replace sdX)
sudo dd if="$(readlink -f ./result/iso/*.iso)" of=/dev/sdX bs=4M status=progress oflag=sync
```

**4: Install**<br>

Plug in flash drive into your desired host and boot. <br>
Let it work and wait until it powers down.<br>
Remove flash drive, boot it up again and you are done.<br><br>

<br>

> [!CAUTION]
> __The secret file is stored in plaintext in /nix/store INSIDE the USB stick!__ <br>
> __Format the USB after usage or store it in a safe location!__ <br>

<br>

## **Future plans**

- Disko support.

<br>

## **License**

This project is licensed under the terms of the MIT license.<br>
See the `LICENSE` file in the repository for full details.<br>

Contributions are welcomed.

