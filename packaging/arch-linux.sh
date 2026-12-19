#!/bin/bash

set -e

cd "$(dirname "$0")"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *arch*) ;;
  *) echo "Not on arch"; exit 1 ;;
esac

OUT_DIR="/root/$(basename "$0" .sh)/packages"

# makepkg refuses root; the build user nobody must be able to access its cwd
# ("git refuses to run with an inaccessible cwd") - hence cd /tmp, not /root.
cd /tmp

pacman -Sy

pacman -S --noconfirm --needed \
  git \
  base-devel \
  python3

rm -rf nbfc-gtk

runuser -u nobody -- git clone https://github.com/nbfc-linux/nbfc-gtk

cd nbfc-gtk/pkgbuilds/nbfc-gtk-git

runuser -u nobody -- makepkg -d

PKG=$(ls | grep pkg.tar.zst | grep -v debug)

mkdir -p "$OUT_DIR"

cp "$PKG" "$OUT_DIR/"

pacman -U --noconfirm "$OUT_DIR/$PKG"