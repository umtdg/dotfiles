# Shared Module

Configuration used on more than one platform.

`default.nix` is a system-level module (NixOS and nix-darwin). The rest is
home-manager configuration:

- `home-manager.nix`: every platform
- `workstation.nix`: only on platforms where a gui/desktop is needed

## Layout

```text
.
├── config             # Config files not written in Nix
├── default.nix        # nixpkgs config and overlays
├── files.nix          # Non-Nix, static configuration files (now immutable!)
├── home-manager.nix   # The goods; most all shared config lives here
├── packages.nix       # List of packages installed on every platform
├── programs.nix       # List of programs configured via Home Manager
├── workstation.nix    # Configuration for platforms with GUI/desktop environments
```
