#!/bin/bash
set -euo pipefail

# vars
PACMAN_CONF="/etc/pacman.conf"

echo "checking in "$PACMAN_CONF""

# check for uncommented multilib
echo "checking multilib config"
if grep -qE '^[[:space:]]*\[multilib\]' "$PACMAN_CONF"; then
    echo "multilib already enabled"
    exit 0
fi

# checks for commented multilib
if ! grep -qE '^[[:space:]]*#[[:space:]]*\[multilib\]' "$PACMAN_CONF" ||
   ! grep -qE '^[[:space:]]*#[[:space:]]*Include[[:space:]]*=[[:space:]]*/etc/pacman.d/mirrorlist' "$PACMAN_CONF"; then
    echo "couldn't find expected multilib config in pacman.conf"
    exit 1
fi

# uncomments multilib and include lines
sudo sed -i '/^[[:space:]]*#\[multilib\]/,/^[[:space:]]*#Include[[:space:]]*=[[:space:]]*\/etc\/pacman.d\/mirrorlist/ s/^[[:space:]]*#//' "$PACMAN_CONF"
echo "multilib enabled"

echo "starting system update"
sudo pacman -Syu

echo "multilib enabled"
