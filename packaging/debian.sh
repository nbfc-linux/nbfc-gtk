#!/bin/bash

set -e
export DEBIAN_FRONTEND=noninteractive

cd "$(dirname "$0")"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *debian*|*ubuntu*) ;;  # Mint 21: ID_LIKE=ubuntu without debian
  *) echo "Not on debian"; exit 1 ;;
esac

OUT_DIR="/root/$(basename "$0" .sh)/packages"
ARCH=$(dpkg --print-architecture)

apt update

apt install -y --no-install-recommends man-db \
  ca-certificates \
  git \
  make \
  python3

# With an argument, build that source tree instead of cloning from GitHub.
if [ $# -ge 1 ]; then
  [ -d "$1" ] || { echo "Not a directory: $1"; exit 1; }
  SRC="$1"
else
  rm -rf nbfc-gtk
  git clone https://github.com/nbfc-linux/nbfc-gtk
  SRC=nbfc-gtk
fi

cd "$SRC"

VERSION=$(./get_version.sh)

make

DEST_DIR=/tmp/nbfc-gtk.build

rm -rf "$DEST_DIR"

mkdir -p "$DEST_DIR/DEBIAN"

make DESTDIR="$DEST_DIR" install

install -Dm644 doc/nbfc-gtk.1 "$DEST_DIR/usr/share/man/man1/nbfc-gtk.1"

find "$DEST_DIR" -path '*/share/man/*' -type f ! -name '*.gz' -exec gzip -9 -n -f {} +

INSTALLED_SIZE=$(find "$DEST_DIR" -type f -not -path "$DEST_DIR/DEBIAN/*" -printf '%s\n' | awk '{s+=$1} END {printf "%d\n", s/1024}')

# fix(lintian E:extended-description-is-empty): provide an extended description
cat > "$DEST_DIR/DEBIAN/control" <<'EOF'
Package: nbfc-gtk
Version: @VERSION@
Architecture: all
Maintainer: Benjamin Abendroth <braph93@gmx.de>
Installed-Size: @INSTALLED_SIZE@
Depends: python3, python3-gi, gir1.2-gtk-4.0, polkitd
Section: python
Priority: optional
Homepage: https://github.com/nbfc-linux/nbfc-gtk
Description: Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)
 nbfc-gtk is a simple GTK4-based graphical user interface for the Notebook
 Fan Control daemon (nbfc-linux). It allows monitoring of temperatures and
 fan speeds and adjusting fan control behavior on Linux notebooks.
EOF

sed -i \
  -e "s|@VERSION@|$VERSION|g" \
  -e "s|@INSTALLED_SIZE@|$INSTALLED_SIZE|g" \
  "$DEST_DIR/DEBIAN/control"

cat > "$DEST_DIR/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database /usr/share/applications || :
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache /usr/share/icons/hicolor || :
EOF
chmod 755 "$DEST_DIR/DEBIAN/postinst"

cat > "$DEST_DIR/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database /usr/share/applications || :
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache /usr/share/icons/hicolor || :
EOF
chmod 755 "$DEST_DIR/DEBIAN/postrm"

mkdir -p "$DEST_DIR/usr/share/doc/nbfc-gtk"
cat > "$DEST_DIR/usr/share/doc/nbfc-gtk/copyright" <<'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: nbfc-gtk
Source: https://github.com/nbfc-linux/nbfc-gtk

Files: *
Copyright: 2025 Benjamin Abendroth
License: GPL-3+
EOF

BUILD_DATE=$(date +%F)
cat > "$DEST_DIR/usr/share/doc/nbfc-gtk/changelog" <<EOF
nbfc-gtk ($VERSION) stable; urgency=medium

  * Package built on $BUILD_DATE.

 -- Benjamin Abendroth <braph93@gmx.de>  $(date -R)
EOF
gzip -9 -n -f "$DEST_DIR/usr/share/doc/nbfc-gtk/changelog"

# md5sums sorted bytewise (LC_ALL=C) like fpm/Ruby.
(cd "$DEST_DIR" && find . -type f -not -path './DEBIAN/*' -printf '%P\n' | LC_ALL=C sort | while IFS= read -r f; do md5sum "$f"; done) > "$DEST_DIR/DEBIAN/md5sums"

PKG="$OUT_DIR/nbfc-gtk_${VERSION}_${ARCH}.deb"
mkdir -p "$OUT_DIR"
dpkg-deb --build --root-owner-group -Zgzip "$DEST_DIR" "$PKG"


apt install -y "$PKG"

man -w nbfc-gtk >/dev/null 2>&1 || { echo "nbfc-gtk.1 man page not available after install"; exit 1; }
