#!/bin/bash
# xuat_ban.sh so_ban [apk|win|linux ...]   vi du: xuat_ban.sh 0.15 apk win
# Can: Godot 4.7.2 va export templates cung ban; ban apk can them Android SDK, Java (khai trong Godot) va khoa ky:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH, GODOT_ANDROID_KEYSTORE_RELEASE_USER=guitroi, GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
# Lam tren ban sao trong xuat/, khong dung toi game_hd.
set -e; G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; D="$(cd "$(dirname "$0")/.." && pwd)"; V=${1:?can so ban, vi du 0.15}; shift
[ $# = 0 ] && set -- apk win; O="$D/xuat/$V"; mkdir -p "$O"
for m in "$@"; do
	T=$(mktemp -d "$D/xuat/du_an_XXXX"); cp -r "$D/game_hd/." "$T/"; cp "$D"/ban_thu/*.json "$T/"; bash "$D/cong_cu/giu_hinh.sh" "$T"
	case $m in
		apk) cp "$D/export_android_mau.cfg" "$T/export_presets.cfg"; F=GuiTroi_$V.apk
			sed -i "s/^version\/name=.*/version\/name=\"$V\"/; s/^version\/code=.*/version\/code=${V#*.}/" "$T/export_presets.cfg"; cp "$D/bieu_tuong/icon.png" "$T/icon.png"; cp "$D/bieu_tuong/nguoi.png" "$T/nguoi_icon.png"; cp "$D/bieu_tuong/nen.png" "$T/nen_icon.png";;
		win) cp "$D/export_presets_mau.cfg" "$T/export_presets.cfg"; F=GuiTroi.exe;;
		linux) cp "$D/export_presets_mau.cfg" "$T/export_presets.cfg"; F=GuiTroi.x86_64;;
	esac
	"$G" --headless --path "$T" --import >/dev/null 2>&1 || true
	"$G" --headless --path "$T" --export-release $m "$O/$F" >"$O/$m.txt" 2>&1 || true
	[ -s "$O/$F" ] && echo "xong: $O/$F" || { echo "HONG $m, xem $O/$m.txt"; exit 1; }
done
