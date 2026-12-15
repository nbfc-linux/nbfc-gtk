#!/bin/bash

FPM=fpm.ruby4.0
DEST_DIR=/tmp/nbfc-gtk.build

set -e

cd "$(dirname "$0")"

grep -i suse /etc/os-release || {
  echo "Not on Open Suse";
  exit 1
}

zypper -n --gpg-auto-import-keys install --no-recommends \
  git \
  make \
  python3 \
  ruby \
  rpm-build

export PATH="$HOME/.local/share/gem/ruby/4.0.0/bin/:$PATH"

type $FPM || {
  gem install --user-install fpm
}

rm -rf nbfc-gtk

git clone https://github.com/nbfc-linux/nbfc-gtk

cd nbfc-gtk

VERSION=$(./get_version.sh)

make

make DESTDIR="$DEST_DIR" install

$FPM -s dir -t rpm \
  -n nbfc-gtk \
  -v "$VERSION" \
  --license "GPLv3" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)" \
  --url "https://github.com/nbfc-linux/nbfc-gtk" \
  --depends "python3-gobject" \
  --depends "typelib-1_0-Gtk-4_0" \
  --depends "polkit" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

zypper -n install --allow-unsigned-rpm ./nbfc-gtk-*.rpm
