#!/bin/bash

set -e

cd "$(dirname "$0")"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *opensuse*) ;;
  *) echo "Not on opensuse"; exit 1 ;;
esac

OUT_DIR="/root/$(basename "$0" .sh)/packages"

zypper -n --gpg-auto-import-keys install --no-recommends man \
  git \
  make \
  python3 \
  rpm-build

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

RPM_TOPDIR=/tmp/nbfc-gtk.rpm

rm -rf "$RPM_TOPDIR"

mkdir -p "$RPM_TOPDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

cat > "$RPM_TOPDIR/SPECS/nbfc-gtk.spec" <<'EOF'
Name:           nbfc-gtk
Version:        @VERSION@
Release:        1
Summary:        Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)
License:        GPL-3.0-or-later
URL:            https://github.com/nbfc-linux/nbfc-gtk
Packager:       Benjamin Abendroth <braph93@gmx.de>
BuildArch:      noarch
Requires:       python3-gobject
Requires:       typelib-1_0-Gtk-4_0
Requires:       polkit

# fpm parity: fpm wrote no shebang Requires; suppress rpm's auto-generated ones
%define __script_requires /usr/bin/true

# fpm parity: fpm wrote no desktop-file provides
%define __desktop_provides /usr/bin/true

%description
Graphical User Interface (GUI) for NBFC-Linux (Gtk-based)

%install
rm -rf %{buildroot}
make -C @SRCDIR@ DESTDIR=%{buildroot} install
install -Dm644 @SRCDIR@/doc/nbfc-gtk.1 %{buildroot}%{_mandir}/man1/nbfc-gtk.1
find %{buildroot} -path '*/share/man/*' -type f ! -name '*.gz' -exec gzip -9 -f {} +

%files
/usr/bin/nbfc-gtk
/usr/share/applications/nbfc-gtk.desktop
/usr/share/icons/hicolor/256x256/apps/nbfc-gtk.png
%{_mandir}/man1/nbfc-gtk.1*

%post
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database %{_datadir}/applications || :
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache %{_datadir}/icons/hicolor || :

%postun
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database %{_datadir}/applications || :
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache %{_datadir}/icons/hicolor || :

%clean
rm -rf %{buildroot}

EOF

sed -i \
  -e "s|@SRCDIR@|$PWD|g" \
  -e "s|@VERSION@|$VERSION|g" \
  "$RPM_TOPDIR/SPECS/nbfc-gtk.spec"

cat >> "$RPM_TOPDIR/SPECS/nbfc-gtk.spec" <<EOF
%changelog
* $(LC_ALL=C date '+%a %b %d %Y') Benjamin Abendroth <braph93@gmx.de> - $VERSION-1
- Update to $VERSION
EOF

rpmbuild --define "_topdir $RPM_TOPDIR" -bb "$RPM_TOPDIR/SPECS/nbfc-gtk.spec"

mkdir -p "$OUT_DIR"

cp "$RPM_TOPDIR"/RPMS/*/*.rpm "$OUT_DIR/"

# Tumbleweed image excludes docs by default; override so man pages install.
mkdir -p /etc/zypp/zypp.conf.d
printf '[main]\nrpm.install.excludedocs = false\n' > /etc/zypp/zypp.conf.d/99-nbfc-docs.conf
zypper -n install --allow-unsigned-rpm "$OUT_DIR"/nbfc-gtk-*.rpm

man -w nbfc-gtk >/dev/null 2>&1 || { echo "nbfc-gtk.1 man page not available after install"; exit 1; }
