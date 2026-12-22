extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta a folha de uma fase (uma imagem so) e monta as faixas do cenario.
## Uso: godot --headless --path . --script tools/preparar_folha.gd -- mansao|inverno|cidade arte-nova/FOLHA.png

const W := 1280
const OUT := "res://cenarios/"
# pecas na folha: [x0, y0, x1, y1]
const BOX := {
	"parede": [20, 18, 469, 455], "susto_1": [487, 13, 995, 495], "susto_2": [1007, 14, 1526, 500],
	"bau": [14, 510, 281, 712], "mao": [310, 473, 471, 710], "caixa": [521, 472, 722, 711],
	"estante": [33, 729, 207, 1010], "porta": [258, 730, 512, 1002], "piano": [546, 748, 809, 1006],
	"armadura": [865, 733, 1051, 1005], "castical": [1093, 724, 1281, 1010], "espelho": [1319, 720, 1500, 1004],
	"floresta": [44, 16, 462, 430], "castelo": [508, 12, 1009, 429], "vila": [1048, 32, 1517, 421],
	"ourico": [13, 495, 263, 695], "treno": [287, 510, 555, 703], "pinguins": [598, 453, 748, 712],
	"raposa": [15, 734, 259, 1009], "coruja": [270, 733, 550, 947], "lago": [500, 902, 869, 1004],
	"placa": [848, 730, 1051, 1008], "arbusto": [1048, 790, 1303, 1005], "lanterna": [1340, 721, 1515, 1008],
	"cidade": [28, 18, 471, 415], "outro": [525, 18, 968, 415], "chuvisco": [992, 0, 1526, 428],
	"fliperama": [22, 442, 215, 688], "triciclo": [147, 477, 572, 683], "poste": [539, 436, 709, 687],
	"robo": [2, 722, 259, 997], "morcego": [241, 734, 551, 963], "portal": [524, 715, 728, 1006],
	"loja": [742, 716, 997, 994], "banca": [1019, 720, 1272, 997], "moita": [1270, 744, 1534, 990],
}
var _src: Image


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	_src = Image.load_from_file(a[1])
	_src.convert(Image.FORMAT_RGBA8)
	_src.fix_alpha_edges()
	if a[0] == "mansao":
		_mansao()
	elif a[0] == "cidade":
		_cidade()
	else:
		_inverno()
	print(a[0], " pronta")
	quit()


func _mansao() -> void:
	# parede: um painel e o espelho dele, sem emenda; estante e espelho ficam entre as janelas
	var far := _new(W, 623)
	var p := _cut("parede", 640, 623)
	far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i(0, 0))
	p.flip_x()
	far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i(640, 0))
	_put(far, "espelho", 640, 612, 0.98)
	_put(far, "estante", 0, 612, 1.0)
	far.save_png(OUT + "mansao_longe.png")
	# moveis
	var mid := _new(W, 440)
	for m in [["porta", 170, 1.12], ["castical", 480, 0.8], ["piano", 790, 0.92], ["armadura", 1100, 0.95]]:
		_put(mid, m[0], m[1], 356, m[2])
	mid.save_png(OUT + "mansao_meio.png")
	# chao: cinco vaos entre as vigas, alternando os dois desenhos de tijolo
	var floor_ := _new(W, 162)
	var a := _bay(1055, 1308)
	var b := _bay(1055, 1308)
	var other := _src.get_region(Rect2i(778, 582, 277, 110))
	other.resize(256, 112, Image.INTERPOLATE_LANCZOS)
	b.blit_rect(other, Rect2i(0, 0, 256, 112), Vector2i(0, 50))
	for i in 5:
		floor_.blit_rect(b if i % 2 == 1 else a, Rect2i(0, 0, 256, 162), Vector2i(i * 256, 0))
	floor_.save_png(OUT + "mansao_chao.png")
	_obstacles([["bau", 0.46], ["mao", 0.47], ["caixa", 0.46]], Color(1.0, 0.84, 0.45))
	for n in ["susto_1", "susto_2"]:
		_cut(n, 0, 0, 1.4).save_png(OUT + n + ".png")


func _inverno() -> void:
	var far := _new(W, 623)
	var p := _cut("floresta", 640, 623)
	far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i.ZERO)
	p.flip_x()
	far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i(640, 0))
	far.save_png(OUT + "inverno_longe.png")
	var mid := _new(W, 440)
	for m in [["castelo", 255, 0.84], ["placa", 540, 0.62], ["arbusto", 650, 0.42], ["vila", 875, 0.72], ["raposa", 1085, 0.52], ["lanterna", 1215, 0.72]]:
		_put(mid, m[0], m[1], 362, m[2])
	mid.save_png(OUT + "inverno_meio.png")
	# chao: um trecho largo repetido duas vezes
	var n := 40
	var x0 := 860
	var im := _src.get_region(Rect2i(x0, 511, 640, 179))
	for x in n:
		var f := float(x + 1) / float(n + 1)
		for y in 179:
			im.set_pixel(640 - n + x, y, im.get_pixel(640 - n + x, y).lerp(_src.get_pixel(x0 - n + x, 511 + y), f))
	for y in range(20, 179):
		for x in 640:
			im.set_pixel(x, y, Color(im.get_pixel(x, y), 1.0))
	im.resize(640, 166, Image.INTERPOLATE_LANCZOS)
	var floor_ := _new(W, 166)
	for i in 2:
		floor_.blit_rect(im, Rect2i(0, 0, 640, 166), Vector2i(i * 640, 0))
	floor_.save_png(OUT + "inverno_chao.png")
	_obstacles([["ourico", 0.43], ["treno", 0.44], ["pinguins", 0.44], ["coruja", 0.38]], Color(0.10, 0.10, 0.38))
	_cut("lago", 500, 62).save_png(OUT + "lago.png")


func _cidade() -> void:
	# a mesma cidade dos dois lados do portal
	for n in ["cidade", "outro"]:
		var far := _new(W, 623)
		var p := _cut(n, 640, 623)
		far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i.ZERO)
		p.flip_x()
		far.blit_rect(p, Rect2i(0, 0, 640, 623), Vector2i(640, 0))
		for y in 623:   # tudo opaco
			for x in W:
				far.set_pixel(x, y, Color(far.get_pixel(x, y), 1.0))
		far.save_png(OUT + n + "_longe.png")
	var mid := _new(W, 440)
	for m in [["loja", 190, 1.05], ["moita", 420, 0.52], ["banca", 650, 0.90], ["robo", 850, 0.62], ["moita", 1080, 0.72]]:
		_put(mid, m[0], m[1], 362, m[2])
	mid.save_png(OUT + "cidade_meio.png")
	# chao: as pedras de cima ficam mais fundas, para o heroi pisar nelas
	var n := 40
	var x0 := 768
	var wd := 754
	var im := _src.get_region(Rect2i(x0, 498, wd, 172))
	for x in n:
		var f := float(x + 1) / float(n + 1)
		for y in 172:
			im.set_pixel(wd - n + x, y, im.get_pixel(wd - n + x, y).lerp(_src.get_pixel(x0 - n + x, 498 + y), f))
	for y in 172:
		for x in wd:
			im.set_pixel(x, y, Color(im.get_pixel(x, y), 1.0))
	var top := im.get_region(Rect2i(0, 0, wd, 20))
	var low := im.get_region(Rect2i(0, 20, wd, 152))
	top.resize(640, 46, Image.INTERPOLATE_LANCZOS)
	low.resize(640, 129, Image.INTERPOLATE_LANCZOS)
	var floor_ := _new(W, 166)
	for i in 2:
		floor_.blit_rect(top, Rect2i(0, 0, 640, 46), Vector2i(i * 640, 0))
		floor_.blit_rect(low, Rect2i(0, 0, 640, 120), Vector2i(i * 640, 46))
	floor_.save_png(OUT + "cidade_chao.png")
	_obstacles([["fliperama", 0.42], ["triciclo", 0.44], ["poste", 0.46], ["morcego", 0.36]], Color(0.70, 1.0, 0.92))
	_cut("chuvisco", 0, 0, 1.0).save_png(OUT + "chuvisco.png")
	_cut("portal", 0, 0, 1.15).save_png(OUT + "portal.png")


## Obstaculos com um halo em volta, para se destacarem do cenario.
func _obstacles(list: Array, halo: Color) -> void:
	for o in list:
		var c := _cut(o[0], 0, 0, o[1])
		var im := _new(c.get_width() + 20, c.get_height() + 20)
		im.blit_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(10, 10))
		var out := im.duplicate()
		for y in im.get_height():
			for x in im.get_width():
				var px := im.get_pixel(x, y)
				if px.a > 0.95:
					continue
				var best := 9.0
				for dy in range(-6, 7):
					for dx in range(-6, 7):
						var q := Vector2i(x + dx, y + dy)
						if q.x >= 0 and q.y >= 0 and q.x < im.get_width() and q.y < im.get_height() and im.get_pixelv(q).a > 0.5:
							best = minf(best, Vector2(dx, dy).length())
				var h := Color(halo, clampf(1.0 - (best - 1.0) / 6.0, 0.0, 1.0) * 0.8)
				out.set_pixel(x, y, h.blend(px))
		out.save_png(OUT + o[0] + ".png")


func _new(w: int, h: int) -> Image:
	return Image.create(w, h, false, Image.FORMAT_RGBA8)


func _cut(n: String, w: int, h: int, k: float = 1.0) -> Image:
	var b: Array = BOX[n]
	var im := _src.get_region(Rect2i(b[0], b[1], b[2] - b[0] + 1, b[3] - b[1] + 1))
	if not n in ["parede", "floresta", "cidade", "outro"]:
		_only_main(im)
	im.resize(w if w > 0 else int(im.get_width() * k), h if h > 0 else int(im.get_height() * k), Image.INTERPOLATE_LANCZOS)
	return im


## Coloca a peca com o pe em y, centrada em x, dando a volta na emenda da faixa.
func _put(on: Image, n: String, x: int, y: int, k: float) -> void:
	var im := _cut(n, 0, 0, k)
	for dx in [-W, 0, W]:
		on.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x + dx - im.get_width() / 2, y - im.get_height()))


## Um vao do chao; o fim se mistura com o que vem antes do comeco, para repetir sem emenda.
func _bay(x0: int, x1: int) -> Image:
	var n := 16
	var im := _src.get_region(Rect2i(x0, 533, x1 - x0, 160))
	var w := im.get_width()
	for x in n:
		var f := float(x + 1) / float(n + 1)
		for y in 160:
			im.set_pixel(w - n + x, y, im.get_pixel(w - n + x, y).lerp(_src.get_pixel(x0 - n + x, 533 + y), f))
	for y in 160:   # tudo opaco
		for x in w:
			var c := im.get_pixel(x, y)
			if c.a > 0.5:
				im.set_pixel(x, y, Color(c, 1.0))
	im.resize(256, 162, Image.INTERPOLATE_LANCZOS)
	return im


## Apaga pedacos soltos (poeira e pontas de pecas vizinhas): fica so a maior mancha.
func _only_main(im: Image) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	var tag := PackedInt32Array()
	tag.resize(w * h)
	var best := 0
	var best_n := 0
	var id := 0
	for s in w * h:
		if tag[s] != 0 or d[s * 4 + 3] < 24:
			continue
		id += 1
		tag[s] = id
		var todo := PackedInt32Array([s])
		var n := 0
		while n < todo.size():
			var i := todo[n]
			n += 1
			for j in [i - 1 if i % w > 0 else -1, i + 1 if i % w < w - 1 else -1, i - w, i + w]:
				if j >= 0 and j < w * h and tag[j] == 0 and d[j * 4 + 3] >= 24:
					tag[j] = id
					todo.append(j)
		if n > best_n:
			best_n = n
			best = id
	for i in w * h:
		if tag[i] != best:
			im.set_pixel(i % w, i / w, Color(0, 0, 0, 0))
