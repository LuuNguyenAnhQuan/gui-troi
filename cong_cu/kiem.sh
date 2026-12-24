#!/bin/bash
# kiem.sh [-j N] [phan1 phan2 ...]  chay cac bai tu kiem (mac dinh 1 bai mot luc), moi bai mot cho luu rieng; khong ghi phan nao thi chay het ds_kiem.txt
# FPS=30: thu nhu may yeu (mac dinh 60 hinh moi giay). HET=giay: qua bay nhieu giay thi bo bai do (mac dinh 300). Loi script cung la hong, du bai bao DAT.
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; D="$(cd "$(dirname "$0")" && pwd)"; H="$D/../game_hd"; J=1; [ "$1" = -j ] && { J=$2; shift 2; }
[ $# = 0 ] && set -- $(grep -v '^#' "$D/ds_kiem.txt")
O=$(mktemp -d /tmp/kiem_XXXX); HET=${HET:-300}; export G H O HET
E=$(timeout 60 $G --headless --path "$H" --check-only --script main.gd 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error" | head -12); [ -n "$E" ] && { echo "$E"; exit 1; }
printf '%s\n' "$@" | xargs -P$J -I{} sh -c 'mkdir -p "$O/{}"; s=$(date +%s); XDG_DATA_HOME="$O/{}/d" timeout $HET $G --headless --path "$H" --fixed-fps ${FPS:-60} -- --auto="$O/{}" --part={} >"$O/{}.txt" 2>&1; echo $(($(date +%s)-s)) >"$O/{}.giay"'
X=0
for p in "$@"; do
	f="$O/$p.txt"; k=$(grep -a 'KET Q' "$f" | tail -1); n=$(grep -ac 'SCRIPT ERROR' "$f")
	[ -z "$k" ] && k="CHUA XONG"; [ "$n" -gt 0 ] && k="$k, HONG vi $n loi script"
	case "$k" in *HONG*|*CHUA*) X=1;; esac
	echo "== $p: $k ($(cat "$O/$p.giay")s)"
	grep -a "HONG\|SCRIPT ERROR\|hong:" "$f" | grep -v "KET Q\|^DAT" | awk '!s[$0]++' | cut -c1-260
done
echo "log: $O"; exit $X
