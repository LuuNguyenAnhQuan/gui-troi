#!/bin/bash
# quan_tri.sh thong_bao "Tối nay 20 giờ bảo trì"   | loi_chao "..." | cam_noi "Tên" phút | khoa "Tên" | mo_khoa "Tên" | bao_xau | tinh_hinh
D="$(cd "$(dirname "$0")" && pwd)"; R="${RIENG:-$D/rieng}"
K=$(sed -n 's/.*http_key: "\([^"]*\)".*/\1/p' "$R/may_chu.yml"); C=$(sed -n 's/^socket:.*port: \([0-9]*\).*/\1/p' "$R/may_chu.yml")
python3 -I - "$1" "$2" "$3" <<'P' | curl -s --data-binary @- -K <(echo "url = \"http://127.0.0.1:$C/v2/rpc/quan_tri?unwrap&http_key=$K\""); echo
import sys, json
lam, a, b = sys.argv[1:4]
d = {"lam": lam}
if lam in ("thong_bao", "loi_chao"): d["chu"] = a
elif a: d["ten"] = a
if b: d["phut"] = float(b)
print(json.dumps(d))
P
