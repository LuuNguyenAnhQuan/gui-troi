extends RefCounted
# Doc hinh trong res://hinh, cat khung, tao ban lat va ban chop trang.

var spr := {}
var maps := {}
var bando := {}    # to ban do the gioi: {"cho": {vung: [x, y]}, "noi": [[a, b, do cong]]}
var cho := {}      # vung -> Vector2 tren to do
var san := {}      # ban do vung san boss, san_boss.gd muon vao maps khi can

func _tex(img: Image) -> ImageTexture:
	return ImageTexture.create_from_image(img)

func image(n: String) -> Image:
	var img := Image.new()
	var e := img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://hinh/%s.png" % n))
	if e != OK:
		push_error("Thieu hinh " + n)
	return img

# ban trang de chop khi trung don
func trang(n: String) -> void:
	var w := image(n)
	w.convert(Image.FORMAT_RGBA8)
	for y in w.get_height():
		for x in w.get_width():
			if w.get_pixel(x, y).a > 0.1:
				w.set_pixel(x, y, Color.WHITE)
	spr[n]["white"] = _tex(w)

func load_all() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://hinh/hinh.json"))
	maps = d["maps"]
	san = d["san"]
	bando = d["bando"]
	for k in bando["cho"]:
		cho[k] = Vector2(bando["cho"][k][0], bando["cho"][k][1])
	for n in d["spr"]:
		var s: Dictionary = d["spr"][n]
		var img := image(n)
		img.convert(Image.FORMAT_RGBA8)
		s["tex"] = _tex(img)
		var fl: Image = img.duplicate()
		fl.flip_x()
		s["flip"] = _tex(fl)
		if s.has("trang") or n in ["dalan", "dacon", "nang", "qua", "han", "gau", "cop", "khoi", "matroi", "linhan", "ambinh", "song", "tom", "haiau", "chuot", "luong", "san", "ly", "ke", "ho", "ran", "khi", "bdao", "blua", "gian", "quyhang", "chan", "dbang", "vlac", "bua", "bongr", "marung", "horung", "phe", "rechu", "casau", "loan", "cocyem", "thu5", "tphuong", "cungky", "songdu", "hontron", "mtroi", "congcong", "saoroi", "caithanh", "gianhan", "thuytoc", "giatran", "loiphong", "hondoi", "remo", "quytrao", "gachoi", "damuc", "hoabi", "hoabi2", "tamda", "magio", "cuatuong", "khilong", "thienbinh", "dodang", "chotda", "laodo"]:
			var w: Image = img.duplicate()
			for y in w.get_height():
				for x in w.get_width():
					if w.get_pixel(x, y).a > 0.1:
						w.set_pixel(x, y, Color.WHITE)
			s["white"] = _tex(w)
		spr[n] = s

# ve khung f, hang r; p = diem giua chan
func draw(c: CanvasItem, n: String, p: Vector2, f := 0, r := 0, flip := false, white := false, k := 1.0, tint := Color.WHITE) -> void:
	var s: Dictionary = spr[n]
	var w: float = s["w"]
	var h: float = s["h"]
	var col := f % int(s["n"])
	if flip:
		col = int(s["n"]) - 1 - col
	var t: Texture2D = s["white"] if white and s.has("white") else (s["flip"] if flip else s["tex"])
	c.draw_texture_rect_region(t, Rect2((p - Vector2(w * k / 2.0, h * k)).round(), Vector2(w, h) * k), Rect2(col * w, r * h, w, h), tint)
