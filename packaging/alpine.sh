#!/bin/sh

set -e

cd "$(dirname "$0")"

osr=/etc/os-release; [ -r "$osr" ] || osr=/usr/lib/os-release
[ -r "$osr" ] || { echo "Unsupported OS"; exit 1; }
. "$osr"
case " ${ID:-} ${ID_LIKE:-} " in
  *alpine*) ;;
  *) echo "Not on alpine"; exit 1 ;;
esac

# The frontend is Python + GTK4; the Makefile bundles the sources into a
# single executable python script. py3-gobject3 provides the GI bindings
# (import gi / Gtk 4.0), gtk4.0 the toolkit itself.
DEPENDS="python3 py3-gobject3 gtk4.0 polkit hicolor-icon-theme"
MAKEDEPS="python3"
apk add abuild build-base git $MAKEDEPS $DEPENDS

# With an argument, build that source tree instead of cloning from GitHub.
if [ $# -ge 1 ]; then
  [ -d "$1" ] || { echo "Not a directory: $1"; exit 1; }
  SRC="$1"
else
  rm -rf nbfc-gtk
  git clone https://github.com/nbfc-linux/nbfc-gtk
  SRC=nbfc-gtk
fi

# busybox sed's BRE only captures correctly when the capture group is
# followed by .* in the pattern (a pattern ending in a literal quote
# captures to end of line, trailing comma included).
VERSION=$(sed -n 's/^VERSION *= *"\([^"]*\).*/\1/p' "$SRC/src/main.py" | head -1)

# abuild builds in place: APKBUILD, source tarball and the generated src/pkg
# trees all live in the working directory. Stage the source tree as a tarball
# named like an upstream release, so the APKBUILD's source/sha512sums
# machinery works unchanged.
rm -rf apkbuild
mkdir -p "apkbuild/work/nbfc-gtk-$VERSION"
cp -a "$SRC/." "apkbuild/work/nbfc-gtk-$VERSION/"
tar -C apkbuild/work -czf "apkbuild/nbfc-gtk-$VERSION.tar.gz" "nbfc-gtk-$VERSION"
SHA512=$(sha512sum "apkbuild/nbfc-gtk-$VERSION.tar.gz" | cut -d' ' -f1)
cd apkbuild

# The APKBUILD, written inplace: version, arch, deps and checksum are
# substituted below, everything else is fixed.
cat > APKBUILD <<'EOF'
pkgname=nbfc-gtk
pkgver=@VERSION@
pkgrel=0
pkgdesc="GTK4 frontend for nbfc-linux fan control"
maintainer="Benjamin Abendroth <braph93@gmx.de>"
url="https://github.com/nbfc-linux/nbfc-gtk"
arch="@ARCH@"
license="GPL-3.0-or-later"
depends="@DEPENDS@"
makedepends="@MAKEDEPS@"
options="!check"
source="$pkgname-$pkgver.tar.gz"
sha512sums="@SHA512@  $pkgname-$pkgver.tar.gz"

prepare() {
  cd "$builddir"
  # Nothing to generate: the Makefile bundles the python sources itself.
  true
}

build() {
  cd "$builddir"
  # The default target bundles src/*.py into the nbfc-gtk.py executable.
  make
}

package() {
  cd "$builddir"
  make DESTDIR="$pkgdir" install
}
EOF
sed -i -e "s|@VERSION@|$VERSION|g" -e "s|@ARCH@|$(uname -m)|g" \
  -e "s|@DEPENDS@|$DEPENDS|g" -e "s|@MAKEDEPS@|$MAKEDEPS|g" \
  -e "s|@SHA512@|$SHA512|g" APKBUILD

# abuild refuses to run as root without -F; the build happens inside a
# throwaway podman container, so that is fine here. The generated signing key
# must be trusted system-wide, or abuild's own repository index step fails
# with "UNTRUSTED signature".
abuild-keygen -a -n
cp /root/.config/abuild/*.rsa.pub /etc/apk/keys/
abuild -F

# Move the built package where build.py picks it up. abuild writes it under
# REPODEST (/root/.local/share/abuild/<repo>/<arch>/ by default).
mkdir -p /root/alpine/packages
rm -f /root/alpine/packages/*.apk
find /root/.local/share/abuild -name "nbfc-gtk-$VERSION-r0.apk" -exec cp -a {} /root/alpine/packages/ \;

# Prove the package is installable: apk installs a local .apk file with
# --allow-untrusted (the signing key is not in the target's trust store).
apk add --allow-untrusted /root/alpine/packages/nbfc-gtk-*.apk
nbfc-gtk --version
echo "nbfc-gtk: installed OK"