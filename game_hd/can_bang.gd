extends RefCounted
# Moc suc manh. suc = game.pl.suc(). Dung chung cho HUD, tui do, ai san boss.
const MOC := [
	{"tu": 0, "ten": "Chân Đất", "col": Color("#e8e4da")},
	{"tu": 50, "ten": "Tráng Sĩ", "col": Color("#6fd16a")},
	{"tu": 100, "ten": "Dũng Tướng", "col": Color("#5ab8ff")},
	{"tu": 150, "ten": "Anh Hùng", "col": Color("#c58bff")},
	{"tu": 200, "ten": "Thần Tướng", "col": Color("#ff9a4a")},
	{"tu": 250, "ten": "Bất Tử", "col": Color("#ffd23f")}]
var game

func bac(suc: int) -> int:                 # 0..5
	var b := 0
	for i in MOC.size():
		if suc >= MOC[i]["tu"]:
			b = i
	return b

func moc(suc: int) -> Dictionary:
	return MOC[bac(suc)]

func moc_sau(suc: int) -> int:             # suc can de len bac ke tiep, -1 la da cao nhat
	var b := bac(suc)
	return MOC[b + 1]["tu"] if b + 1 < MOC.size() else -1
