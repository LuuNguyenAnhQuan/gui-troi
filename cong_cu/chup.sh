#!/bin/bash
# chup.sh phan [thu_muc_ra]  chay mot bai kiem co man hinh ao, moi _shot("ten") thanh 1 png
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; H="$(cd "$(dirname "$0")/../game_hd" && pwd)"; O=${2:-$(mktemp -d /tmp/chup_XXXX)}; mkdir -p "$O"
E=$(timeout 60 $G --headless --path "$H" --check-only --script main.gd 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error" | head -12); [ -n "$E" ] && { echo "$E"; exit 1; }
XDG_DATA_HOME="$O/d" timeout 170 xvfb-run -a -s "-screen 0 960x540x24" $G --path "$H" --disable-vsync --resolution 960x540 --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 -- --auto="$O" --part=$1 >"$O/log.txt" 2>&1
ls "$O"/*.png; grep -a "HONG\|SCRIPT ERROR" "$O/log.txt" | head
