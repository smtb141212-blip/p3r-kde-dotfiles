#!/usr/bin/env bash
set -e
mkdir -p ~/.local/share/plasma/plasmoids ~/.config/kitty
cp -r plasmoids/org.kde.p3rmenu plasmoids/org.kde.p3rhud ~/.local/share/plasma/plasmoids/
cp kitty/kitty.conf ~/.config/kitty/kitty.conf
systemctl --user restart plasma-plasmashell
echo "P3R KDE widgets & Kitty config installed!"
