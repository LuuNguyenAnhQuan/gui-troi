#!/bin/bash
# giu_hinh.sh thu_muc_game: danh dau hinh "giu nguyen" truoc khi xuat (art.gd doc thang file png). Thieu buoc nay thi ban xuat mat het hinh.
for f in "$1"/hinh/*.png; do printf '[remap]\n\nimporter="keep"\n' > "$f.import"; done
