#!/bin/bash

DEST_DIR=/tmp/nbfc-gtk.build

set -e

cd "$(dirname "$0")"

command -v apt-get >/dev/null || {
  echo "Not on a Debian family distro";
  exit 1
}

apt update

apt install -y \
  git \
  make \
  python3 \
  ruby \
  binutils

export PATH="$(ruby -r rubygems -e 'print Gem.user_dir')/bin:$PATH"

type fpm || {
  gem install --user-install fpm
}

rm -rf nbfc-gtk

git clone https://github.com/nbfc-linux/nbfc-gtk

cd nbfc-gtk

VERSION=$(./get_version.sh)

make

make DESTDIR="$DEST_DIR" install

fpm -s dir -t deb \
  -n nbfc-gtk \
  -v "$VERSION" \
  --license "GPLv3" \
  --maintainer "Benjamin Abendroth (braph93@gmx.de)" \
  --description "Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)" \
  --url "https://github.com/nbfc-linux/nbfc-gtk" \
  --depends "python3-gi" \
  --depends "gir1.2-gtk-4.0" \
  --depends "polkitd" \
  --prefix / \
  -C "$DEST_DIR" \
  usr

apt install -y ./nbfc-gtk_*.deb
