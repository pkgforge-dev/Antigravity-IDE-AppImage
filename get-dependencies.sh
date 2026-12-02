#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm patchelf libnss_nis nss-mdns nss imagemagick

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Getting binary..."
echo "---------------------------------------------------------------"

case "$ARCH" in
	x86_64)  farch=x64;;
	aarch64) farch=arm;;
esac

BASE_URL="https://antigravity.google"
link=$(curl -fsSL --compressed "$BASE_URL/download" | grep -oP "https://edgedl[.]me[.]gvt1[.]com/edgedl/release2/j0qc3/antigravity/stable/[0-9]+[.][0-9]+[.][0-9]+-[0-9]+/linux-${farch}/Antigravity%20IDE[.]tar[.]gz" | head -n 1)

curl -sSfL --retry 30 --retry-connrefused "$link" -o /tmp/temp.tar.gz
echo "$(echo "$link" | grep -oP 'stable/\K[0-9]+\.[0-9]+\.[0-9]+')" > ~/version

mkdir -p ./AppDir/bin ./AppDir/share/applications
curl -sL "https://aur.archlinux.org/cgit/aur.git/plain/antigravity-ide.desktop?h=antigravity-ide" | sed 's|^Exec=/usr/bin/|Exec=|g' > ./AppDir/antigravity-ide.desktop
tar -xvzf /tmp/temp.tar.gz --strip-components=1 -C ./AppDir/bin

# The bundled code.png is 1024x1024; use a 512x512 copy for the AppImage icon.
magick ./AppDir/bin/resources/app/resources/linux/code.png \
	-resize 512x512! -depth 8 -strip -define png:compression-level=9 \
	./AppDir/.DirIcon
cp ./AppDir/.DirIcon ./AppDir/antigravity-ide.png
curl -sL "https://aur.archlinux.org/cgit/aur.git/plain/antigravity-ide-url-handler.desktop?h=antigravity-ide" | sed 's|^Exec=/usr/bin/|Exec=|g' > ./AppDir/share/applications/antigravity-ide-url-handler.desktop
