#!/bin/bash
# kiem_mang.sh [thu_muc_anh]  thu choi online: can may chu thu dang mo o 127.0.0.1:7350. Co thu muc anh thi hai nguoi dau chay co hinh.
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; D="$(cd "$(dirname "$0")" && pwd)"; H="${DU_AN:-$D/../game_hd}"; O=$(mktemp -d /tmp/mang_XXXX); export THU_MANG=$(date +%s | tail -c 7)
curl -s 127.0.0.1:7350/healthcheck >/dev/null || { echo "may chu chua mo"; exit 1; }
E=$(timeout 60 $G --headless --path "$H" --check-only --script main.gd 2>&1 | grep -A2 "SCRIPT ERROR\|Parse Error" | head -12); [ -n "$E" ] && { echo "$E"; exit 1; }
c() { # phan, thu muc may
	mkdir -p "$O/$2"; local m="--headless" x=""; [ -n "$A" ] && { [ $1 = mangA ] || [ $1 = mangH ] || [ $1 = mangK ]; } && { m="--resolution 960x540 --rendering-driver opengl3 --audio-driver Dummy"; x="xvfb-run -a"; }
	XDG_DATA_HOME="$O/$2" timeout 110 $x $G $m --path "$H" -- --auto="${A:-$O}" --part=$1 $3 >"$O/$1.txt" 2>&1; }
# RIENG_HAI=1: chi thu canh hai cua so mot may (can thu_*.json trong du an: DU_AN=thu muc xuat)
A=$1; [ -n "$A" ] && mkdir -p "$A"
[ -n "$RIENG_HAI" ] && { c mangH mayh & sleep 1; c mangI mayh --nguoi=2 & wait; }
[ -z "$RIENG_HAI" ] && { c mangA may1 & c mangB may2 & wait
grep -aq "SCRIPT ERROR\|^HONG" "$O/mangA.txt" || { c mangC may1; c mangD may3; c mangE may1; c mangF may1 & c mangG may3 & wait; c mangK may4; }; }; X=0; DS="A B C D E F G K"; [ -n "$RIENG_HAI" ] && DS="H I"
for p in $DS; do f="$O/mang$p.txt"; [ -f $f ] || { echo "== mang$p BO QUA (bai truoc hong)"; X=1; continue; }; k=$(grep -a "KET Q" $f | tail -1); grep -aq "SCRIPT ERROR" $f && k="$k HONG vi loi script"; case "$k" in ""|*HONG*) X=1;; esac; echo "== ${k:-mang$p CHUA XONG}"; grep -a -A3 "^HONG\|SCRIPT ERROR" $f | cut -c1-200 | head -14; done
echo "log: $O"; exit $X
