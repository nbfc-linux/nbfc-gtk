#!/bin/sh

set -e

PROJECT=nbfc-gtk
FAMILY=opensuse
REPO=https://github.com/nbfc-linux/nbfc-gtk

die() {
  echo "$0: $1" >&2
  exit 1
}

usage() {
  cat <<EOF
Usage: $0 [OPTION]...

Builds the $PROJECT package for the $FAMILY family.

Options:
  --source <DIR>       Build the source tree in <DIR> instead of cloning
                       $REPO. The tree is copied into the build directory;
                       the original is never modified.
  --package-dir <DIR>  Copy the built package to <DIR>
                       (default: current working directory).
  --no-os-check        Build even when the OS is not of the $FAMILY family.
  --install            Install the built package after building.
  --test               Test the installed package (requires --install).
  --help               Show this help and exit.
EOF
}

SOURCE=
PACKAGE_DIR=$(pwd)
OS_CHECK=yes
INSTALL=
TEST=

while [ $# -gt 0 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --source=*)
      SOURCE=${1#--source=}
      ;;
    --source)
      [ $# -ge 2 ] || die "--source needs a value"
      SOURCE=$2
      shift
      ;;
    --package-dir=*)
      PACKAGE_DIR=${1#--package-dir=}
      ;;
    --package-dir)
      [ $# -ge 2 ] || die "--package-dir needs a value"
      PACKAGE_DIR=$2
      shift
      ;;
    --no-os-check)
      OS_CHECK=no
      ;;
    --install)
      INSTALL=yes
      ;;
    --test)
      TEST=yes
      ;;
    *)
      die "unknown option: $1 (see --help)"
      ;;
  esac
  shift
done

if [ -n "$TEST" ] && [ -z "$INSTALL" ]; then
  die "--test requires --install"
fi

# A relative --package-dir must resolve against the caller's cwd; the script
# cd's into the build directory before delivering, so normalize here.
case "$PACKAGE_DIR" in
  /*) ;;
  *) PACKAGE_DIR="$(pwd)/$PACKAGE_DIR" ;;
esac

if [ "$(id -u)" -ne 0 ]; then
  die "must run as root"
fi

if [ "$OS_CHECK" = yes ]; then
  osr=/etc/os-release
  [ -r "$osr" ] || osr=/usr/lib/os-release
  [ -r "$osr" ] || die "cannot read os-release; use --no-os-check"
  . "$osr"
  case " ${ID:-} ${ID_LIKE:-} " in
    *opensuse*) ;;
    *) die "not an opensuse-family system; use --no-os-check" ;;
  esac
fi

BUILD_DIR="${TMPDIR:-/tmp}/${PROJECT}.${FAMILY}.build"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

SRC="$BUILD_DIR/src"




zypper -n --gpg-auto-import-keys install --no-recommends man \
  git \
  make \
  python3 \
  rpm-build

# Source tree: --source copies it into the build directory (the original is
# never modified); without --source the project is cloned from GitHub.
if [ -n "$SOURCE" ]; then
  [ -d "$SOURCE" ] || die "not a directory: $SOURCE"
  cp -a "$SOURCE" "$SRC"
else
  git clone "$REPO" "$SRC"
fi

cd "$SRC"

VERSION=$(./get_version.sh)

make

RPM_TOPDIR="$BUILD_DIR/nbfc-gtk.rpm"

rm -rf "$RPM_TOPDIR"

mkdir -p "$RPM_TOPDIR/BUILD" "$RPM_TOPDIR/RPMS" "$RPM_TOPDIR/SOURCES" "$RPM_TOPDIR/SPECS" "$RPM_TOPDIR/SRPMS"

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

mkdir -p "$PACKAGE_DIR"
rm -f "$PACKAGE_DIR"/nbfc-gtk-*.rpm

cp "$RPM_TOPDIR"/RPMS/noarch/nbfc-gtk-$VERSION-1.noarch.rpm "$PACKAGE_DIR/"

# Tumbleweed image excludes docs by default; override so man pages install.
mkdir -p /etc/zypp/zypp.conf.d
printf '[main]\nrpm.install.excludedocs = false\n' > /etc/zypp/zypp.conf.d/99-nbfc-docs.conf
if [ -n "$INSTALL" ]; then
  zypper -n install --allow-unsigned-rpm "$PACKAGE_DIR"/nbfc-gtk-*.rpm
fi
if [ -n "$TEST" ]; then
  man -w nbfc-gtk >/dev/null 2>&1 || { echo "nbfc-gtk.1 man page not available after install"; exit 1; }
fi
