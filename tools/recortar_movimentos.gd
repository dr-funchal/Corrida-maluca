extends SceneTree
## Recorta as folhas de movimentos: poses (personagens/<p>_{bola,estica,planar,pisao,arranca}.png), caixote,
## paredes, efeitos e a galinha professora (cenarios/).
## Uso: godot --headless --path . -s tools/recortar_movimentos.gd -- arte-nova/movimentos.png arte-nova/movimentos_objetos.png

const Players = preload("res://data/players.gd")
const ROWS := [1, 0, 3, 2]     # jogador de cada fileira da folha
const POSES := ["bola", "estica", "planar", "pisao", "arranca"]
const THINGS := [["caixote", "caixote_quebra"], ["parede_gelo", "parede_gelo_quebra"], ["parede_biscoito", "parede_biscoito_quebra"],
	["fx_nuvem", "fx_impacto", "fx_rastro"], ["aula_duplo", "aula_planar", "aula_pisao", "aula_arranca"]]
const HEIGHT := {"caixote": 92, "parede_gelo": 236, "parede_biscoito": 236, "fx_nuvem": 90, "fx_impacto": 130, "fx_rastro": 90}


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var sheet := _load(a[0])
	var y := _split(sheet, Rect2i(Vector2i.ZERO, sheet.get_size()), 4, true)
	for r in 4:
		var cells := _split(sheet, y[r], 5, false)
		var pre: String = Players.LIST[ROWS[r]]["prefix"]
		var run := Image.load_from_file("res://personagens/%s_r0.png" % pre)
		var k := float(run.get_height()) * 0.92 / float(_trim(sheet, cells[4]).get_height())
		for c in 5:
			var im := _trim(sheet, cells[c])
			im.resize(maxi(1, int(im.get_width() * k)), maxi(1, int(im.get_height() * k)), Image.INTERPOLATE_LANCZOS)
			im.save_png("res://personagens/%s_%s.png" % [pre, POSES[c]])
	var obj := _load(a[1])
	var rows := _split(obj, Rect2i(Vector2i.ZERO, obj.get_size()), 5, true)
	var kw := 0.0
	for r in 5:
		var names: Array = THINGS[r]
		var cells := _split(obj, rows[r], names.size(), false)
		for c in names.size():
			var n: String = names[c]
			var im := _trim(obj, cells[c])
			if n.begins_with("aula"):
				if n == "aula_duplo" or n == "aula_arranca":   # tira a sombra solta no chao
					im = _no_shadow(im)
				kw = 190.0 / float(im.get_height())
			elif HEIGHT.has(n):
				kw = float(HEIGHT[n]) / float(im.get_height())
			# a figura quebrada usa a mesma escala da inteira (kw da anterior)
			im.resize(maxi(1, int(im.get_width() * kw)), maxi(1, int(im.get_height() * kw)), Image.INTERPOLATE_LANCZOS)
			im.save_png("res://cenarios/%s.png" % n)
	print("recorte pronto")
	quit()


func _load(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im


## Divide a area em n faixas pelos n-1 maiores vaos sem tinta (linhas se 'rows', senao colunas).
func _split(im: Image, area: Rect2i, n: int, rows: bool) -> Array:
	var len := area.size.y if rows else area.size.x
	var other := area.size.x if rows else area.size.y
	var gaps: Array = []
	var start := -1
	var seen := false
	for i in len:
		var ink := false
		for j in range(0, other, 2):
			var p := area.position + (Vector2i(j, i) if rows else Vector2i(i, j))
			if im.get_pixelv(p).a > 0.45:
				ink = true
				break
		if not ink:
			if start < 0 and seen:
				start = i
		else:
			seen = true
			if start >= 0:
				gaps.append([i - start, (start + i) / 2])
				start = -1
	gaps.sort_custom(func(x, z) -> bool: return x[0] > z[0])
	var cuts: Array = [0]
	for k in mini(n - 1, gaps.size()):
		cuts.append(gaps[k][1])
	cuts.append(len)
	cuts.sort()
	assert(cuts.size() == n + 1, "nao achei %d figuras" % n)
	var out: Array = []
	for k in n:
		if rows:
			out.append(Rect2i(area.position.x, area.position.y + cuts[k], area.size.x, cuts[k + 1] - cuts[k]))
		else:
			out.append(Rect2i(area.position.x + cuts[k], area.position.y, cuts[k + 1] - cuts[k], area.size.y))
	return out


func _trim(im: Image, area: Rect2i) -> Image:
	var part := im.get_region(area)
	for y in part.get_height():
		for x in part.get_width():
			if part.get_pixel(x, y).a < 0.08:
				part.set_pixel(x, y, Color(0, 0, 0, 0))
	return part.get_region(part.get_used_rect())


func _no_shadow(im: Image) -> Image:
	for y in range(int(im.get_height() * 0.88), im.get_height()):
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a < 0.8 or (absf(c.r - c.b) < 0.12 and c.r < 0.75):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
	return im.get_region(im.get_used_rect())
