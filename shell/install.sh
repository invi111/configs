#!/bin/sh

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG_DIR=${XDG_CONFIG_HOME:-"$HOME/.config"}

link_config() {
    source=$1
    destination=$2

    if [ ! -f "$source" ]; then
        printf 'error: source config not found: %s\n' "$source" >&2
        return 1
    fi

    destination_dir=$(dirname -- "$destination")
    mkdir -p "$destination_dir"

    if [ -L "$destination" ]; then
        existing_target=$(readlink "$destination")
        if [ "$existing_target" = "$source" ]; then
            printf 'unchanged: %s\n' "$destination"
            return 0
        fi
    elif [ -e "$destination" ]; then
        :
    else
        existing_target=
    fi

    if [ -e "$destination" ] || [ -L "$destination" ]; then
        timestamp=$(date '+%Y%m%d%H%M%S')
        backup="$destination.backup.$timestamp"
        suffix=0
        while [ -e "$backup" ] || [ -L "$backup" ]; do
            suffix=$((suffix + 1))
            backup="$destination.backup.$timestamp.$suffix"
        done
        mv "$destination" "$backup"
        printf 'backed up: %s -> %s\n' "$destination" "$backup"
    fi

    ln -s "$source" "$destination"
    printf 'linked: %s -> %s\n' "$destination" "$source"
}

link_config "$SCRIPT_DIR/config.fish" "$CONFIG_DIR/fish/config.fish"
link_config "$SCRIPT_DIR/kitty.conf" "$CONFIG_DIR/kitty/kitty.conf"
link_config "$SCRIPT_DIR/current-theme.conf" "$CONFIG_DIR/kitty/current-theme.conf"
