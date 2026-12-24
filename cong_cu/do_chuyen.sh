#!/bin/bash
# do_chuyen.sh thu_muc_ra van(dau|giua|cuoi) so_hoi_da_ke id,id,...   robot choi may chuyen rieng, in gio theo loai hoi (TAY=do kheo, GIO=giay that toi da)
G=${GODOT:-$(command -v godot || echo /home/user/tools/godot)}; D="$(cd "$(dirname "$0")" && pwd)"; mkdir -p "$1"
python3 "$D/do_chuyen_van.py" "$1/van"
XDG_DATA_HOME="$1/d" timeout ${GIO:-280} $G --headless --path "$D/../game_hd" --fixed-fps 60 -- --choi="$1" --tay=${TAY:-0.5} --toi=99 --gio=400000 --che=pl --cay --giong=${GIONG:-1} --luu="$1/van/$2.json" --chuyen="$3:$4" 2>&1 | grep --line-buffered -av "khung [0-9]* ms" >"$1/log.txt"
grep -a "^\S* *\S* *\S* *MAU\|MAU\|CHUYEN \|XONG\|LOI\|!!\|SCRIPT ERROR" "$1/log.txt" | cut -c1-1200
