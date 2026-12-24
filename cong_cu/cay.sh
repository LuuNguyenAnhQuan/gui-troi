#!/bin/bash
# cay.sh thu_muc_ra [luu.json giay_da_choi]  robot choi Phieu Luu tu dau (hoac tu ban luu da pha dao) toi khi het thu de nhan
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; H="$(cd "$(dirname "$0")/../game_hd" && pwd)"; mkdir -p "$1"; X=(--choi="$1" --tay=0.5 --toi=53 --gio=400000 --che=pl --cay); [ -n "$2" ] && X+=(--luu="$2" --truoc="$3")
XDG_DATA_HOME="$1/d" timeout ${GIO:-7000} $G --headless --path "$H" --fixed-fps 60 -- "${X[@]}" 2>&1 | grep --line-buffered -av "khung [0-9]* ms" >"$1/log.txt"
