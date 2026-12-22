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

# Nagram's branding guidelines reserve its icon for upstream distributions.
fluent=https://raw.githubusercontent.com/microsoft/fluentui-system-icons
fluent=$fluent/fc17b65170bb67729df153108c3d1b58688d9576
icons=/usr/share/icons/hicolor/scalable/apps
mkdir -p "$icons"
wget -O "$icons/xyz.nextalone.nagram.desktop.svg" \
	"$fluent/assets/Send/SVG/ic_fluent_send_48_color.svg"
wget -O "$licenses/LICENSE.fluentui-system-icons" "$fluent/LICENSE"

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ffmpeg-mini webkit2gtk-4.1-mini
