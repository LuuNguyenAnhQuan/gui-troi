#!/bin/bash
# kiem.sh [-j N] phan1 phan2 ...  chay cac bai tu kiem (mac dinh 1 bai mot luc), moi bai mot cho luu rieng
G=/home/user/tools/godot; H="$(cd "$(dirname "$0")/../game_hd" && pwd)"; J=1; [ "$1" = -j ] && { J=$2; shift 2; }
O=$(mktemp -d /tmp/kiem_XXXX); export G H O
E=$(timeout 60 $G --headless --path "$H" --check-only --script main.gd 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error" | head -12); [ -n "$E" ] && { echo "$E"; exit 1; }
printf '%s\n' "$@" | xargs -P$J -I{} sh -c 'mkdir -p "$O/{}"; XDG_DATA_HOME="$O/{}/d" timeout 170 $G --headless --path "$H" --fixed-fps 60 -- --auto="$O/{}" --part={} >"$O/{}.txt" 2>&1'
for p in "$@"; do echo "== $p: $(grep -a 'KET Q' "$O/$p.txt" || echo CHUA XONG)"; grep -a "HONG\|SCRIPT ERROR\|hong:" "$O/$p.txt" | grep -v "KET Q" | awk '!s[$0]++' | cut -c1-260; done; echo "log: $O"
