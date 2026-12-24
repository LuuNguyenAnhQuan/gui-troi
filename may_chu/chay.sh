#!/bin/bash
# chay.sh: mo may chu Gui Troi. Can san: NAKAMA=duong dan toi file nakama, DB=nguoi:matkhau@dia_chi:cong/ten_kho (Postgres).
# Lan dau tu sinh khoa rieng vao may_chu/rieng/ (khong duoc dua len mang, khong gui cho ai).
# May that sau Caddy/nginx: dat DIA_CHI=127.0.0.1 luc chay lan dau, de cong game (7350) va cong gRPC (7349) khong lo ra Internet. Bo trong thi may trong mang nha vao duoc.
set -e; umask 077
D="$(cd "$(dirname "$0")" && pwd)"; R="${RIENG:-$D/rieng}"; mkdir -p "$R"
: "${NAKAMA:?can NAKAMA=duong dan toi nakama}"; : "${DB:?can DB=nguoi:matkhau@dia_chi:cong/kho}"
k() { head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'; }
[ -f "$R/may_chu.yml" ] || cat > "$R/may_chu.yml" <<Y
name: guitroi
logger: {level: info, stdout: true}
session: {encryption_key: "$(k)", refresh_encryption_key: "$(k)", token_expiry_sec: 3600, refresh_token_expiry_sec: 2592000, single_socket: true, single_match: true, single_party: true}
socket: {server_key: "guitroi-1", address: "${DIA_CHI:-}", port: ${CONG:-7350}, max_message_size_bytes: 4096, max_request_size_bytes: 262144}
runtime: {http_key: "$(k)", js_entrypoint: "index.js"}
console: {address: "127.0.0.1", port: ${CONG_QT:-7351}, username: "quantri", password: "$(k)", signing_key: "$(k)"}
mfa: {storage_encryption_key: "$(k | cut -c1-32)"}
Y
"$NAKAMA" migrate up --database.address "$DB" >/dev/null
export NAKAMA_TELEMETRY=0      # khong gui thong ke su dung cho hang lam Nakama
exec "$NAKAMA" --config "$R/may_chu.yml" --database.address "$DB" --runtime.path "$D/mo_dun"
