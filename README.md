<h1 align="center">
  <img src="logo.png" alt="Logo" width="320">
  <div>NixOS-anytime</div>
  <div>
    <img src="https://github.com/QuackHack-McBlindy/nixos-anytime/actions/workflows/ci.yml/badge.svg" alt="CI">
    <img src="https://img.shields.io/badge/license-MIT-black?style=flat-square&logo=opensourceinitiative&logoColor=white" alt="License">
    <img src="https://img.shields.io/badge/NixOS-27.05-5277C3?style=flat-square&logo=nixos&logoColor=white" alt="NixOS">
  </div>
  <a href="https://github.com/sponsors/QuackHack-McBlindy"><img src=".github/sponsor.svg" alt="GitHub Sponsors"></a>
  <a href="https://buymeacoffee.com/quackhackmcblindy"><img src=".github/sponsor_coffee.svg" alt="Buy Me a Coffee"></a>
</h1>


<br>

# **Automated & Offline Flake Installer via USB**

NixOS-anytime provides a flake that builds a completely offline ISO installer for a user provided flake.<br>
Installing your operating system has never been easier: no need for kexec, transfer keys, plug in monitor or keyboard.<br>

If a flake path is not provided the built ISO will automatically install a minimal NixOS system with GNOME.<br>

The ISO will format and partition your hosts disk as ext4 with 8GB swap. <br>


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

<br>

**1: Build the installer** <br>

<br>
Run the following command to build your installer ISO: <br>

```bash
nix run github:QuackHack-McBlindy/nixos-anytime -- \
  --host "hostname" \
  --flake "github:user/repo" \
  --secret-path "/var/lib/sops-nix/keys.txt" \
  --secret-file "/path/to/keys.txt"
```

<br>

**Arguments** <br>

| Argument | Required | Description |
|---|---|---|
| `--user` | Conditional | Username for the default NixOS configuration. Only required when `--flake` is not provided. |
| `--host` | Yes | Hostname of the target machine. |
| `--flake` | No | Path to the NixOS flake to install. Accepts a local path or a GitHub flake reference. If omitted, a default minimal NixOS configuration with GNOME is used. |
| `--secret-path` | No | Destination path where the user's configuration expects the secret key to be available on the installed system (e.g. an age key used by sops-nix). |
| `--secret-file` | Conditional | Local path to the secret key file to bundle into the installer. Required when `--secret-path` is specified. |

**Examples** <br>

Build using the default configuration:

```bash
nix run github:QuackHack-McBlindy/nixos-anytime -- \
  --user "username" \
  --host "hostname"
```

<br>
Build using a GitHub flake: <br>

```bash
nix run github:QuackHack-McBlindy/nixos-anytime -- \
  --host "hostname" \
  --flake "github:user/repo"
```

<br>
Build using a flake that uses secrets: <br>

```bash
nix run github:QuackHack-McBlindy/nixos-anytime -- \
  --host "hostname" \
  --flake "github:user/repo" \
  --secret-path "/var/lib/sops-nix/keys.txt" \
  --secret-file "/path/to/keys.txt"
```

<br>

> [!NOTE]
> `--secret-path` specifies where the key is expected by your NixOS configuration.<br>
> `--secret-file` specifies which local file is bundled into the installer.<br>

<br>

> [!CAUTION]
> __The secret file is stored in plaintext in /nix/store INSIDE the USB stick!__ <br>
> __Format the USB after usage or store it in a safe location!__ <br>

<br>


**2: Pre-flash check**<br>

Ensure that your built ISO version match your hosts `system.stateVersion`, if it does not you must update it inside your flake and rebuild the ISO.<br>
The ISO version is in the filename.<br>

Run:<br>

```bash
ls result/iso
```

**3: Flash to USB**<br>

```bash
# dd result to flash drive (replace sdX)
sudo dd if="$(readlink -f ./result/iso/*.iso)" of=/dev/sdX bs=4M status=progress oflag=sync
```

**4: Install**<br>

Plug in the flash drive into your desired host and boot it. <br>
Let it work and wait until it powers down.<br>
Remove flash drive, boot it up again and you are done.<br><br>



## **Future plans**

- Disko support.

<br>

## **License**

This project is licensed under the terms of the MIT license.<br>
See the `LICENSE` file in the repository for full details.<br>

Contributions are welcomed.

