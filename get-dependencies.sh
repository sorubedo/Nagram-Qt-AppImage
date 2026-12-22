#!/bin/sh

set -eu

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --needed --noconfirm \
	geoclue           \
	gst-libav         \
	gst-plugins-base  \
	gst-plugins-bad   \
	gst-plugins-good  \
	gst-plugin-va     \
	pipewire-audio    \
	pipewire-jack     \
	ttf-dejavu        \
	xcb-util-keysyms

if [ "${DEVEL_RELEASE-}" = 1 ]; then
	package=nagram-desktop-beta-bin
else
	package=nagram-desktop-bin
fi
make-aur-package "$package"

# Include the notices from the matching upstream release.
version=$(pacman -Q "$package" | awk '{print $2; exit}')
tag=v${version%-*}
case "$tag" in
	*beta) tag=${tag%beta}-beta;;
esac
licenses=/usr/share/licenses/$package
mkdir -p "$licenses"
for file in LICENSE LEGAL BRANDING.md; do
	wget -O "$licenses/$file" \
		"https://raw.githubusercontent.com/NextAlone/Nagram-Qt/$tag/$file"
done
echo "https://github.com/NextAlone/Nagram-Qt/tree/$tag" > "$licenses/SOURCE"

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ffmpeg-mini webkit2gtk-4.1-mini
