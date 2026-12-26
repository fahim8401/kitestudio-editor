#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' "$ROOT/package.json" | head -n 1)
ARCH=$(dpkg --print-architecture)
OUT="${1:-$ROOT/out}"
PKG="$OUT/pkg"
rm -rf "$PKG"
(cd "$ROOT" && npm ci --no-audit --no-fund)
mkdir -p "$PKG/DEBIAN" "$PKG/opt/kitestudio" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/icons/hicolor/scalable/apps"
(cd "$ROOT" && tar --exclude=.git --exclude=out -cf - .) | (cd "$PKG/opt/kitestudio" && tar -xf -)
cat > "$PKG/DEBIAN/control" <<CONTROL
Package: kitestudio
Version: $VERSION
Section: video
Priority: optional
Architecture: $ARCH
Maintainer: KiteStudio contributors
Description: Desktop editor for HyperFrames video projects
 Edit text, move elements, adjust voice clips and render HyperFrames projects.
CONTROL
cat > "$PKG/usr/bin/kitestudio" <<'LAUNCHER'
#!/bin/sh
exec /bin/sh /opt/kitestudio/linux/kitestudio "$@"
LAUNCHER
chmod 755 "$PKG/usr/bin/kitestudio" "$PKG/opt/kitestudio/linux/kitestudio"
cp "$ROOT/linux/kitestudio.desktop" "$PKG/usr/share/applications/kitestudio.desktop"
cp "$ROOT/web/logo.svg" "$PKG/usr/share/icons/hicolor/scalable/apps/kitestudio.svg"
mkdir -p "$OUT"
dpkg-deb --root-owner-group --build "$PKG" "$OUT/kitestudio_${VERSION}_${ARCH}.deb"
echo "Built $OUT/kitestudio_${VERSION}_${ARCH}.deb"
