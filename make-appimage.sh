#!/bin/sh

set -eu

ARCH=$(uname -m)
package=$(pacman -Qoq /usr/bin/Nagram)
VERSION=$(pacman -Q "$package" | awk '{print $2; exit}')
VERSION=${VERSION#*:}
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/xyz.nextalone.nagram.desktop.svg
export DESKTOP=/usr/share/applications/xyz.nextalone.nagram.desktop.desktop
export MAIN_BIN=Nagram
export STRACE_BINARY=Nagram
export DEPLOY_PIPEWIRE=1

# Deploy dependencies
helper=$(pacman -Qlq "$package" | awk '/\/TelegramWidgetHelper$/ {print; exit}')
quick-sharun \
	/usr/bin/Nagram \
	"$helper" \
	/usr/lib/libgeoclue-2.so.0 \
	/usr/lib/libwayland-*.so* \
	/usr/lib/libwebkit2gtk-4.1.so* \
	/usr/lib/libxcb-keysyms.so.1 \
	"/usr/share/licenses/$package"

# Keep the helper next to Nagram in the subdirectory used by this release.
helper=${helper#/usr/bin/}
mkdir -p "./AppDir/bin/${helper%/*}"
ln -s ../TelegramWidgetHelper "./AppDir/bin/$helper"

sed -i '/^TryExec=/d' "./AppDir/${DESKTOP##*/}"
echo 'DESKTOPINTEGRATION=0' >> ./AppDir/.env
install -Dm644 nagram.hook ./AppDir/bin/90-nagram.hook

# Turn AppDir into AppImage
quick-sharun --make-appimage

DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage
