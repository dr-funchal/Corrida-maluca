extends SceneTree
## Recorta arte-nova/fases1a5.png (5 panoramas e 20 obstaculos das fases 1 a 5) e
## arte-nova/surpresa.png (galinha, ovo e as maluquices). As pecas sao achadas pelos vaos transparentes.
## Uso: godot --headless --path . --script tools/recortar_fases1a5.gd

const PANS := ["f_campo", "f_deserto", "f_neve", "f_doces", "f_espaco"]
const OBS := [
	[["rock", 72], ["mushroom", 86], ["log", 70], ["fardo", 80]],
	[["cactus", 112], ["rock_sand", 72], ["vaso", 90], ["caveira", 82]],
	[["snowman", 112], ["rock_ice", 76], ["presentes", 92], ["treno_neve", 74]],
	[["lollipop", 116], ["cupcake", 88], ["gelatina", 76], ["rosquinha", 80]],
	[["alien", 92], ["rock_moon", 76], ["crystal", 104], ["robo", 92]]]
const SURPRISE := [
	[["galinha_0", 170], ["galinha_1", 170], ["galinha_2", 170]],
	[["ovo_0", 92], ["ovo_1", 92], ["ovo_2", 150]],
	[["vaca_0", 170], ["vaca_1", 170], ["vaca_2", 112]],
	[["cacto_0", 150], ["cacto_1", 150], ["cacto_2", 150]],
	[["boneco_0", 200], ["boneco_1", 230]],
	[["disco_0", 150], ["disco_1", 230], ["porco", 120]]]


func _init() -> void:
	var img := _load("res://arte-nova/fases1a5.png")
	var rows := _split(img, 10, true)
	for i in 5:
		_back(PANS[i], rows[i])
		var cells := _split(rows[5 + i], 4, false)
		for c in 4:
			_save(cells[c], OBS[i][c][1], "res://cenarios/%s.png" % OBS[i][c][0])
	img = _load("res://arte-nova/surpresa.png")
	rows = _split(img, 6, true)
	for i in 6:
		var cells := _split(rows[i], SURPRISE[i].size(), false)
		for c in cells.size():
			_save(cells[c], SURPRISE[i][c][1], "res://cenarios/%s.png" % SURPRISE[i][c][0])
	quit()


func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	for p in range(3, d.size(), 4):
		if d[p] < 40:
			d[p] = 0
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	return img


## separa a imagem em 'n' partes pelos n-1 maiores vaos transparentes (linhas ou colunas)
func _split(img: Image, n: int, by_rows: bool) -> Array:
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var used: Array = []
	for a in (h if by_rows else w):
		var any := false
		for b in (w if by_rows else h):
			var p := (a * w + b) if by_rows else (b * w + a)
			if d[p * 4 + 3] > 80:
				any = true
				break
		if any:
			used.append(a)
	var gaps: Array = []
	for i in range(1, used.size()):
		if used[i] - used[i - 1] > 1:
			gaps.append([used[i] - used[i - 1], used[i - 1], used[i]])
	gaps.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	assert(gaps.size() >= n - 1, "vaos de menos: %d" % gaps.size())
	var cuts: Array = gaps.slice(0, n - 1)
	cuts.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	var out: Array = []
	var from: int = used[0]
	for i in n:
		var to: int = (cuts[i][1] if i < n - 1 else used[-1]) + 1
		var r := Rect2i(0, from, w, to - from) if by_rows else Rect2i(from, 0, to - from, h)
		var q := img.get_region(r)
		out.append(q.get_region(q.get_used_rect()))
		if i < n - 1:
			from = cuts[i][2]
	return out


func _save(src: Image, h: int, path: String) -> void:
	var im: Image = src.duplicate()
	var f := float(h) / im.get_height()
	im.resize(maxi(1, roundi(im.get_width() * f)), h, Image.INTERPOLATE_LANCZOS)
	im.save_png(path)


## fundo: repete sem espelho (as arvores das duas pontas escondem a emenda)
func _back(id: String, pan: Image) -> void:
	var q := pan.get_region(Rect2i(4, 3, pan.get_width() - 8, pan.get_height() - 6))   # tira a borda da moldura
	var h := 420
	var w := roundi(q.get_width() * float(h) / q.get_height())
	q.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var ov := 24
	var out := q.get_region(Rect2i(0, 0, w - ov, h))
	for x in ov:
		var k := float(x) / ov
		for y in h:
			out.set_pixel(x, y, q.get_pixel(w - ov + x, y).lerp(q.get_pixel(x, y), k))
	var top := out.get_pixel(out.get_width() / 2, 4)
	for y in 60:
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			c.a *= float(y) / 60.0
			out.set_pixel(x, y, c)
	out.save_png("res://cenarios/%s_longe.png" % id)
	print(id, " ", out.get_size(), " ceu=", top.to_html(false))
