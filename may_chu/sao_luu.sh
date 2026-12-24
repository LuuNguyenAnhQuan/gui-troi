#!/bin/bash
# sao_luu.sh sao_luu [thu_muc]   chep kho du lieu ra mot file, giu GIU ban moi nhat (mac dinh 14)
# sao_luu.sh thu file            mo ban sao vao mot kho tam, dem so nguoi va so do, roi xoa kho tam. Kho that khong bi dung toi.
# sao_luu.sh khoi_phuc file ten_kho_moi   mo ban sao vao mot kho MOI (kho do phai chua co); roi doi DB cua chay.sh sang kho nay
# Can DB=nguoi:matkhau@dia_chi:cong/ten_kho nhu chay.sh. Dat vao cron moi dem, va chep file sang may khac.
set -euo pipefail; umask 077
: "${DB:?can DB=nguoi:matkhau@dia_chi:cong/kho}"
D="$(cd "$(dirname "$0")" && pwd)"
u="${DB%%:*}"; r="${DB#*:}"; export PGPASSWORD="${r%@*}"; r="${r##*@}"; kho="${r#*/}"; m="${r%%/*}"
export PGUSER="$u" PGHOST="${m%%:*}" PGPORT="${m##*:}"
dem() { psql -qAt -d "$1" -c "select (select count(*) from users)||' nguoi, '||(select count(*) from storage)||' ban ghi, '||(select count(*) from groups)||' nhom'"; }
case "${1:-}" in
	sao_luu)
		o="${2:-$D/du_lieu/sao_luu}"; mkdir -p "$o"; f="$o/guitroi_$(date -u +%Y%m%d_%H%M%S).dump"
		pg_dump -Fc -d "$kho" -f "$f.tam"; pg_restore -l "$f.tam" >/dev/null; mv "$f.tam" "$f"      # file hong thi khong thay ban cu
		ls -1t "$o"/guitroi_*.dump | tail -n +$((${GIU:-14} + 1)) | while read -r x; do rm -- "$x"; done
		echo "$f ($(du -h "$f" | cut -f1), dang co $(dem "$kho"))";;
	thu)
		t="thu_sao_luu_$$"; createdb "$t"; trap 'dropdb --if-exists "$t"' EXIT
		pg_restore --no-owner -d "$t" "$2"; echo "ban sao mo duoc: $(dem "$t")"; echo "kho that luc nay: $(dem "$kho")";;
	khoi_phuc)
		: "${3:?can ten kho moi}"; createdb "$3"; pg_restore --no-owner -d "$3" "$2"; echo "da mo vao kho $3: $(dem "$3")";;
	*) sed -n 2,5p "$0"; exit 1;;
esac
