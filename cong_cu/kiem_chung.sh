#!/bin/bash
# kiem_chung.sh [thu_muc_anh]  hai may game that choi chung (mangL, mangM) hai may lap to doi (mangP, mangQ), hai nguoi la tim ban danh (mangR, mangS), va mot nguoi lam nhiem vu (mangN). Can may chu THU=1, THU_KHOA = http_key; THU_CONG=127.0.0.1:7450 neu mo o cong khac.
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; D="$(cd "$(dirname "$0")" && pwd)"; O=$(mktemp -d /tmp/chung_XXXX); export THU_MANG=$(date +%s | tail -c 7); A=$1; [ -n "$A" ] && mkdir -p "$A"
c() { mkdir -p "$O/$1"; local m="--headless" x=""; [ -n "$A" ] && [ $1 != mangN ] && { m="--resolution 960x540 --rendering-driver opengl3 --audio-driver Dummy"; x="xvfb-run -a"; }
	XDG_DATA_HOME="$O/$1" timeout ${HET:-240} $x $G $m --path "$D/../game_hd" -- --auto="${A:-$O}" --part=$1 >"$O/$1.txt" 2>&1; }
DS=${PHAN:-mangL mangM mangP mangQ mangR mangS mangN}; for p in $DS; do c $p & done; wait; X=0
for p in $DS; do k=$(grep -a "KET Q" $O/$p.txt | tail -1); grep -aq "SCRIPT ERROR" $O/$p.txt && k="$k HONG vi loi script"; case "$k" in ""|*HONG*) X=1;; esac; echo "== ${k:-$p CHUA XONG}"; grep -a -A3 "^HONG\|SCRIPT ERROR" $O/$p.txt | cut -c1-200 | head -14; done; echo "log: $O"; exit $X
