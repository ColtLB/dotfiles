#!/bin/bash
set -euo pipefail

# vars
PACMAN_CONF="/etc/pacman.conf"

# args

while getopts ":c:" opt; do
    case "$opt" in
        c)
            PACMAN_CONF="$OPTARG"
            ;;
        :)
            echo "Option -$OPTARG requires an argument"
            exit 1
            ;;
        *)
            echo "Usage: $0 [-c config_location]"
            exit 1
            ;;
    esac
done

echo "pacman.conf location set to $PACMAN_CONF"

# checks for valid PACMAN_CONF file
if [[ ! -f "$PACMAN_CONF" || ! -r "$PACMAN_CONF" ]]; then
    echo "configuration file invalid"
    exit 1
fi

# check for uncommented multilib
echo "checking multilib config"
if grep -qE '^[[:space:]]*\[multilib\]' "$PACMAN_CONF" &&
   grep -qE '^[[:space:]]*Include[[:space:]]*=[[:space:]]*/etc/pacman.d/mirrorlist' "$PACMAN_CONF"; then
    echo "multilib already enabled"
    exit 0
fi

# checks for commented multilib
if ! grep -qE '^[[:space:]]*#[[:space:]]*\[multilib\]' "$PACMAN_CONF" ||
   ! grep -qE '^[[:space:]]*#[[:space:]]*Include[[:space:]]*=[[:space:]]*/etc/pacman.d/mirrorlist' "$PACMAN_CONF"; then
    echo "couldn't find expected multilib config in pacman.conf"
    exit 1
fi

# create backup
echo "creating backup at $PACMAN_CONF.bak"
sudo cp "$PACMAN_CONF" "$PACMAN_CONF.bak"

# check backup
if cmp -s "$PACMAN_CONF" "$PACMAN_CONF.bak"; then
    echo "backup verified"
else
    echo "backup verification failed"
    exit 1
fi

# uncomments multilib and include lines
sudo sed -i '/^[[:space:]]*#[[:space:]]*\[multilib\]/,/^[[:space:]]*#[[:space:]]*Include[[:space:]]*=[[:space:]]*\/etc\/pacman.d\/mirrorlist/ s/^[[:space:]]*#//' "$PACMAN_CONF"

# checks for change
if ! grep -qE '^[[:space:]]*\[multilib\]' "$PACMAN_CONF" ||
   ! grep -qE '^[[:space:]]*Include[[:space:]]*=[[:space:]]*/etc/pacman.d/mirrorlist' "$PACMAN_CONF"; then
    echo "failed to enable multilib"
    exit 1
fi

echo "multilib enabled"
