# dotfiles

My dotfiles and NixOS configuration using stow with support for multiple hosts.

Rofi configuration is stripped from [adi1090x/rofi](https://github.com/adi1090x/rofi).

## Installation

### Automatic

Download and run `install.sh` from the installer:

```shell
# curl -fsSLO https://raw.githubusercontent.com/umtdg/dotfiles/nixos/install.sh
# bash install.sh -H <host> -u <user>
```

### Manual

After formatting and partitioning, mount the root at `/mnt`, boot partition at
`/mnt/boot`, and the rest the partitions, then clone the repo:

```shell
# nix-shell -p stow
# git clone -b nixos https://github.com/umtdg/dotfiles /mnt/home/<user>/dotfiles
```

Then add hardware configuration if it doesn't exist in the
`nixos/hosts/<host>/hardware-configuration.nix`. Remember to replace stub `<user>`
and `<host>`.

```shell
# nixos-generate-config --root /mnt --show-hardware-config \
    > /mnt/home/<user>/dotfiles/nixos/hosts/<host>/hardware-configuration.nix
```

Then stow the configuration:

```shell
# HOME=/mnt/home/<user> /mnt/home/<user>/dotfiles/stow-host.sh -H <host> -t /mnt/etc/nixos
# chown -R -h 1000:100 /mnt/home/<user>
```

Exit the `nix-shell` and install:

```shell
# NIXOS_CONFIG=/mnt/home/<user>/dotfiles/nixos/hosts/<host>/configuration.nix nixos-install
# nixos-enter --root /mnt -c 'passwd <user>'
# reboot
```

After logging into the system, spawn alacritty then:

```shell
$ sudo nixos-rebuild switch
```

## Usage

### Rebuilding

Just run the usual `nixos-rebuild` commands.

For testing:

```shell
$ sudo nixos-rebuild test
```

For switching:

```shell
$ sudo nixos-rebuild switch
```

### Linking dotfiles

Use `stow-host.sh` file. See its `stow-host.sh -h` output for its usage. It will
link all packages + host specific overrides at `<package>@<host>` directories.

### Adding a host

#### Manually

- Copy an existing host configuration to `nixos/hosts/<host>` and edit
`configuration.nix`. `user`, `networking.hostName`, and `system.stateVersion`.
- Create `sway@<host>/.config/sway/override.conf` (outputs, inputs, host-only rules)
- Create `waybar@<host>/.config/waybar/override.json` (`modules-right` and
hardware paths)
- Follow [Installation](#installation). `nixos-generate-config` generates the
hardware configuration.

#### During installation

`install.sh` creates all of these automatically as stub files and only thing
need to be done is to commit them after the installation.

## Helpful Scripts

- `adwaita_theme` - GTK-3/4 theme changer for Adwaita
- `end-sudo-session` - Force sudo to require password again
- `fanc` - Fan control for Lenovo/IBM through `/proc/acpi/ibm/fan`
- `net_failover` - Continuously check network failures by pinging gateway address
  and use NetworkManager to disconnect and reconnect or send an arping to gateway
- `randomhex` - Generate random string of given length using lowercase letters and
  numbers from `/dev/urandom`
- `randompass` - Generate random string of given length using uppercase, lowercase
  letters, numbers and special symbols from `/dev/urandom`
- `screenshot` - Take a screenshot of a selection, all outputs, the focused
  monitor, or the focused window
- `sort-by-size` - Display top 10 largest files/directories in a directory
- `webapp-install` - The same script as
  [omarchy-webapp-install](https://github.com/basecamp/omarchy/blob/dev/bin/omarchy-webapp-install)
- `webapp-launch` - The same script as
  [omarchy-launch-webapp](https://github.com/basecamp/omarchy/blob/dev/bin/omarchy-launch-webapp)

## License

Licensed under [MIT](https://github.com/umtdg/dotfiles/blob/main/LICENSE)
