#!/usr/bin/env bash

set -Eeuo pipefail

prog="$(basename "$0")"
script="$(readlink -f "$0")"
orig_args=("$@")

host=''
user=''
mnt=/mnt
branch=nixos
url=https://github.com/umtdg/dotfiles
assume_yes=false

function usage() {
    cat <<EOF
Usage: $prog -H host -u user [-m dir] [-r url] [-b branch] [-y] [-h]

    -H host         host to install. created in the repository if it does not exist
    -u user         login user of that host
    -m dir          where the target system is mounted (default: $mnt)
    -r url          repository to clone, as in "git clone <url>"
    -b branch       branch to clone (default: $branch)
    -y              assume yes to every question
    -h              show this help and exit
EOF
}

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    bold=$'\e[1m'
    dim=$'\e[2m'
    red=$'\e[31m'
    green=$'\e[32m'
    yellow=$'\e[33m'
    blue=$'\e[34m'
    cyan=$'\e[36m'
    reset=$'\e[0m'
else
    bold=''
    dim=''
    red=''
    green=''
    yellow=''
    blue=''
    cyan=''
    reset=''
fi

function step() {
    printf '\n%s===> %s%s\n' "$bold$cyan" "$*" "$reset"
}

function note() {
    printf '    %s\n' "$*"
}

function ok() {
    printf '    %sok:%s %s\n' "$green" "$reset" "$*"
}

function warn() {
    printf '    %swarn:%s %s\n' "$yellow" "$reset" "$*" >&2
}

function rage_quit() {
    printf '    %serror:%s %s\n' "$red" "$reset" "$*" >&2
    exit 1
}

trap 'rage_quit "command failed (line: $LINENO): $BASH_COMMAND"' ERR

function confirm() {
    $assume_yes && return 0

    [ -t 0 ] || rage_quit "no terminal to ask on. pass -y to answer yes to everything"

    local reply
    read -r -p "    $1 [y/N] " reply
    [[ "$reply" == [yY] ]]
}

function choose() {
    if $assume_yes; then
        printf '%s' "${2:0:1}"
        return 0
    fi

    [ -t 0 ] || rage_quit "no terminal to ask on. pass -y to choose default options"

    local reply
    while true; do
        read -r -p "    $1 " reply
        if [[ ${#reply} -eq 1 && "$2" == *"$reply"* ]]; then
            printf '%s' "$reply"
            return 0
        fi
    done
}

function run() {
    printf '    %s$ %s%s\n' "$yellow" "$*" "$reset"
    confirm "Are you sure to run the above command?" || rage_quit "stopped before: $*"
    "$@"
}

while getopts ':H:u:m:b:r:yh' opt; do
    case "$opt" in
        H) host="$OPTARG" ;;
        u) user="$OPTARG" ;;
        m) mnt="${OPTARG%/}" ;;
        r) url="$OPTARG" ;;
        b) branch="$OPTARG" ;;
        y) assume_yes=true ;;
        h) usage; exit 0 ;;
        :) usage >&2; rage_quit "option -$OPTARG needs a value" ;;
        *) usage >$2; rage_quit "unknown option -$OPTARG" ;;
    esac
done

shift $((OPTIND - 1))
[ $# -eq 0 ] || rage_quit "unexpected argument: $1"

name_re='^[a-z][a-z0-9-]*$'
if [[ ! "$host" =~ $name_re ]]; then
    usage >&2
    rage_quit "-H needs a host name (lowercase letters, digits, dashes)"
fi

if [[ ! "$user" =~ $name_re ]]; then
    usage >&2
    rage_quit "-u needs a user name (lowercase letters, digits, dashes)"
fi

home="$mnt/home/$user"
repo="$home/dotfiles"
host_dir="$repo/nixos/hosts/$host"
host_cfg="$host_dir/configuration.nix"
host_hw="$host_dir/hardware-configuration.nix"

step "Checking the environment"

[ "$(id -u)" -eq 0 ] \
    || rage_quit "run this as root from the NixOS installer. switch to root using 'sudo -i'"

for cmd in nixos-install nixos-generate-config nixos-enter; do
    command -v "$cmd" >/dev/null \
        || rage_quit "$cmd not found. this script must run from the NixOS installer"
done

mountpoint -q "$mnt" \
    || rage_quit "$mnt is not a mount point. partition, format, and mount the target first"
if ! mountpoint -q "$mnt/boot"; then
    warn "$mnt/boot is not a mount point. the bootloader needs the EFI partition mounted there"
    confirm "Continue anyway?" || rage_quit "stopped: mount the EFI partition at $mnt/boot"
fi
ok "$mnt is present"

missing=()
for cmd in git stow; do
    command -v "$cmd" >/dev/null || missing+=("$cmd")
done

if [ ${#missing[@]} -gt 0 ]; then
    [ -z "${INSTALL_SH_REEXEC:-}" ] || rage_quit "still missing after nix-shell: ${missing[*]}"
    note "restarting inside nix-shell for missing packages: ${missing[*]}"
    exec env INSTALL_SH_REEXEC=1 nix-shell -p "${missing[@]}" \
        --run "$(printf '%q ' bash "$script" "${orig_args[@]}")"
fi
ok "installer tools present"

note "host = $host"
note "user = $user"
note "url = $url"
note "branch = $branch"
note "repo = $repo"

step "Repository"

if [ -d "$repo/.git" ]; then
    at="$(git -c safe.directory="$repo" -C "$repo" log -1 --format='%D @ %h')"
    ok "already cloned at $repo ($at)"
elif [ -e "$repo" ]; then
    rage_quit "$repo exists but is not a git repository. remove or move it to somewhere else"
else
    run git clone -b "$branch" "$url" "$repo"
fi

[ -x "$repo/stow-host.sh" ] || rage_quit "$repo has no stow-host.sh. wrong branch or repository"

step "Host configuration"

new_host=false
if [ -f "$host_cfg" ]; then
    cfg_user="$(sed -n 's/^ *user = "\([^"]*\)";.*/\1/p' "$host_cfg" | head -n 1)"
    if [ "$cfg_user" != "$user" ]; then
        rage_quit "$host is configured for user '${cfg_user:-?}', not '$user'. fix -u or edit $host_cfg"
    fi

    ok "$host exists and is configured for $user"
else
    note "$host is not in the repository"
    confirm "Create nixos/hosts/$host for user $user?" || rage_quit "stopped: unknown host $host"

    state_version="$(nixos-version | cut -d. -f1,2)"
    host_sway_dir="$repo/sway@$host/.config/sway"
    host_waybar_dir="$repo/waybar@$host/.config/waybar"

    mkdir -p "$host_dir" "$host_sway_dir" "$host_waybar_dir"

    cat >"$host_cfg" <<EOF
{ ... }:
let
    user = "$user";
in
{
    imports = [
        ./hardware-configuration.nix
        ../../modules
    ];

    _module.args = {
        inherit user;
        dotfiles = "/home/\${user}/dotfiles";
    };

    networking.hostName = "$host";

    system.stateVersion = "$state_version";
}

# vim: ai et sw=2 ts=2 sts=2
EOF

    cat >"$host_sway_dir/override.conf" <<EOF
# $host: outputs, inputs, and rules specific to this host.

# vim: filetype=swayconfig sw=4 et
EOF

    cat >"$host_waybar_dir/override.json" <<'EOF'
{
    "modules-right": [
        "sway/language",
        "memory",
        "cpu",
        "network",
        "pulseaudio",
        "idle_inhibitor",
        "clock"
    ]
}
EOF

    new_host=true
    ok "created $host_cfg (stateVersion $state_version) and empty sway/waybar overrides"

    if ! assume_yes && confirm "Edit configuration.nix before installing?"; then
        "${EDITOR:-vim}" "$host_cfg"
    fi
fi

step "Hardware configuration"

generated="$(mktemp)"
trap 'rm -f "$generated"' EXIT

nixos-generate-config --root "$mnt" --show-hardware-config >"$generated"
[ -s "$generated" ] || rage_quit "nixos-generate-config produced nothing"

if [ ! -f "$host_hw" ] || grep -q '^throw ' "$host_hw"; then
    note "no hardware configuration for $host yet. using the generated one from $mnt"
    run install -m 644 "$generated" "$host_hw"
elif diff -q "$host_hw" "$generated" >/dev/null; then
    ok "tracked hardware configuration matches this machine"
else
    warn "the tracked hardware configuration differs from this machine:"
    diff -u --label tracked --label generated "$host_hw" "$generated" | sed 's/^/      /' || true
    note "r: replace the tracked file with the generated one (the old one stays in git)"
    note "k: keep the tracked file as is"
    note "q: quit"
    case "$(choose "[r/k/q]" rkq)" in
        r) install -m 644 "$generated" "$host_hw"; ok "replaced" ;;
        k) warn "keeping the tracked file. the system will not boot if its disks do not match" ;;
        q) rage_quit "stopped: at the hardware configuration"
    esac
fi

step "Linking configuration and dotfiles"

etc="$mnt/etc/nixos"
for f in configuration.nix hardware-configuration.nix; do
    if [ -e "$etc/$f" ] && [ -! L "$etc/$f" ]; then
        backup="$etc/$f.pre-install"
        warn "backing up existing $etc/$f as it is a real file and not a symlink"
        run mv -n "$etc/$f" "$backup"
    fi
done

stow_args=(-H "$host" -t "$etc")
$assume_yes && stow_args+=(-y)
HOME="$home" "$repo/stow-host.sh" "${stow_args[@]}"

if [ "$(readlink -f "$etc/configuration.nix")" != "$host_cfg" ]; then
    rage_quit "$etc/configuration.nix does not point at $host_cfg. previous stow step may be skipped."
fi
ok "$etc/configuration.nix -> $hsot"

step "Ownership of $home"

note "the first normal user gets UID 1000 and group users (100)"
run chown -R -h 1000:100 "$home"

step "Installin NixOS"

note "builds the system first. a failed build changes nothing on $mnt"
run env NIXOS_CONFIG="$host_cfg" nixos-install --root "$mnt"

step "Password for $user"

note "without a password there is no way to log in as $user"
run nixos-enter --root "$mnt" -c "passwd $user"

step "Finished"

ok "$host is installed on $mnt"
note "after the first boot: sudo nixos-rebuild switch"
$new_host && note "commit the new host: nixos/hosts/$host, sway@$host, waybar@$host"
note "commit nixos/hosts/$host/hardware-configuration.nix if it changed"

if ! $assume_yes; then
    note "r: reboot now"
    note "s: shell inside the new system"
    note "q: quit to installer"
    case "$(choose "[r/s/q]" rsq)" in
        r) reboot ;;
        s) nixos-enter --root "$mnt" ;;
        q) ;;
    esac
fi
