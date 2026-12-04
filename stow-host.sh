#!/usr/bin/env bash

set -euo pipefail

prog="$(basename "$0")"

stow_flags=()
host="${STOW_HOST:-$(cat /proc/sys/kernel/hostname)}"
etc=/etc/nixos
assume_yes=false
dry_run=false

function usage() {
    cat <<EOF
Usage: $prog [-R | -D] [-n] [-y] [-H host] [-t dir] [-h]

    (default)   link missing files
    -R          relink. drop stale links, add new ones
    -D          unlink everything this script linked
    -n          dry run
    -y          do not ask for confirmation
    -H host     act for this host (default: $host)
    -t dir      NixOS configuration directory (default: $etc)
    -h          show this help and exit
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

function rage_quit() {
    printf '%serror:%s %s\n' "$red" "$reset" "$*" >&2
    exit 1
}

function run() {
    printf '\n%s%s%s\n  %s$ %s%s\n' "$bold$cyan" "$1" "$reset" "$yellow" "${*:2}" "$reset"

    if ! $assume_yes; then
        [ -t 0 ] || rage_quit "no terminal to confirm on; pass -y to run without asking"
        read -r -p "  Run this? [y/N/a/q] " reply
        case "$reply" in
            y | Y) ;;
            a | A) assume_yes=true ;;
            q | Q) echo "  Stopped."; exit 1 ;;
            *) echo "  Skipped."; return 0 ;;
        esac
    fi

    "${@:2}"

    printf '  %sok%s\n' "$green" "$reset"
}

while getopts ':RDnyH:t:h' opt; do
    case "$opt" in
        R | D) stow_flags+=("-$opt") ;;
        n)
            stow_flags+=(-n -v);
            assume_yes=true;
            dry_run=true; ;;
        y) assume_yes=true ;;
        H) host="$OPTARG" ;;
        t) etc="$OPTARG" ;;
        h) usage; exit 0 ;;
        :) usage >&2; rage_quit "option -$OPTARG needs a value" ;;
        *) usage >&2; rage_quit "unknown option -$OPTARG" ;;
    esac
done
shift $((OPTIND - 1))
[ $# -eq 0 ] || rage_quit "unexpected argument: $1"

cd "$(dirname "$(readlink -f "$0")")"

command -v stow >/dev/null || rage_quit "stow is not installed (try: nix-shell -p stow)"
stow_bin="$(command -v stow)"

[ -n "$host" ] || rage_quit "-H cannot be empty"
[ -f "nixos/hosts/$host/configuration.nix" ] \
    || rage_quit "no nixos/hosts/$host/configuration.nix (use -H to name the host)"

packages=()
for dir in */; do
    pkg="${dir%/}"
    [ "$pkg" = "nixos" ] && continue

    [[ "$pkg" == *@* && "$pkg" != *"@$host" ]] && continue
    packages+=("$pkg")
done

sudo=()
[ -w "$etc" ] || sudo=(sudo)

printf '%shost%s %s\n' "$bold" "$reset" "$host"

if $dry_run && [ ! -d "$etc" ]; then
    printf '\n%s%s does not exist; a real run creates it and links nixos/ and nixos/hosts/%s into it.%s\n' \
        "$yellow" "$etc" "$host" "$reset"
else
    [ -d "$etc" ] || run "Create $etc" "${sudo[@]}" mkdir -pv "$etc"
    run "NixOS shared modules -> $etc" \
        "${sudo[@]}" "$stow_bin" "${stow_flags[@]}" -t "$etc" nixos
    run "NixOS host $host -> $etc" \
        "${sudo[@]}" "$stow_bin" "${stow_flags[@]}" -d nixos/hosts -t "$etc" "$host"
fi

run "Home packages -> $HOME" \
    "$stow_bin" "${stow_flags[@]}" -t "$HOME" "${packages[@]}"
