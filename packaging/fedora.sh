#!/bin/bash

DEST_DIR=/tmp/nbfc-gtk.build

set -e

cd "$(dirname "$0")"

cat /etc/fedora-release || {
  echo "Not on fedora";
  exit 1
}

dnf install -y \
  git \
  make \
  python3 \
  ruby \
  rpmbuild

export PATH="$HOME/.local/share/gem/ruby/bin/:$PATH"

type fpm || {
  gem install --user-install fpm
}

rm -rf nbfc-gtk

git clone https://github.com/nbfc-linux/nbfc-gtk

cd nbfc-gtk

VERSION=$(./get_version.sh)

make

make DESTDIR="$DEST_DIR" install

fpm -s dir -t rpm \
  -n nbfc-gtk \
  -v "$VERSION" \
  --license "GPLv3" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)" \
  --url "https://github.com/nbfc-linux/nbfc-gtk" \
  --depends "python3-gobject" \
  --depends "gtk4" \
  --depends "polkit" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

dnf install -y ./nbfc-gtk-*.rpm
