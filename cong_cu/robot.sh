#!/bin/bash
# robot.sh thu_muc_ra che(pl|truyen) toi [luu.json]  robot choi nhu nguoi tu dau (hoac tu ban luu); ket qua: thu_muc_ra/log.txt (NV=sen: chon nhan vat; SAN=1: re vao san than)
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; H="$(cd "$(dirname "$0")/../game_hd" && pwd)"; mkdir -p "$1"; X=(--choi="$1" --tay=0.3 --toi=$3 --gio=20000); [ "$2" = pl ] && X+=(--che=pl); [ -n "$SAN" ] && X+=(--san); [ -n "$NV" ] && X+=(--nv=$NV); [ -n "$4" ] && X+=(--luu="$4")
XDG_DATA_HOME="$1/d" timeout ${GIO:-1500} $G --headless --path "$H" --fixed-fps 60 -- "${X[@]}" >"$1/log.txt" 2>&1; grep -a "XONG\|LOI\|!!" "$1/log.txt" | tail -12
n=$(grep -ac "SCRIPT ERROR" "$1/log.txt"); [ "$n" != 0 ] && echo "LOI KICH BAN: $n dong" && grep -a -A1 "SCRIPT ERROR" "$1/log.txt" | sort | uniq -c | sort -rn | head -6; true
