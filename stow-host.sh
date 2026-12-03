#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

host="${STOW_HOST:-$(cat /proc/sys/kernel/hostname)}"

hosts=()
for dir in nixos/hosts/*/; do
    hosts+=("$(basename "$dir")")
done

packages=()
for dir in */; do
    pkg="${dir%/}"
    [ "$pkg" = "nixos" ] && continue

    other_host=false
    for h in "${hosts[@]}"; do
        if [[ "$pkg" == *"@$h" && "$h" != "$host" ]]; then
            other_host=true
            break
        fi
    done
    $other_host && continue

    packages+=("$pkg")
done

exec stow "$@" "${packages[@]}"
