extends SceneTree
## Recorta arte-nova/cidades.png (fases 25 a 29, Mundo das Cidades). As faixas e as pecas sao achadas sozinhas
## pelo fundo transparente: cada cidade tem cenario, chefao (4 poses), 3 obstaculos + 2 do voador,
## veiculo + 3 enfeites; no fim, ladrao (4), cartoes-postais (5) e semaforos (2).
## Uso: godot --headless --path . --script tools/recortar_cidades.gd

const SHEET := "res://arte-nova/cidades.png"
const CITIES := ["centro", "paulista", "salvador", "paris", "roma"]
const BOSSES := ["estatua", "transito", "caranguejo", "gargula", "gladiador"]
## quanto da altura do cenario fica (o resto e o piso pintado: o chao e o do jogo)
const KEEP := [0.86, 0.75, 0.83, 0.84, 0.86]
const OBS := [
	[["banca", 96], ["pipoca", 102], ["hidrante", 84], ["pombo", 84], ["pombo_2", 84]],
	[["cone", 80], ["motoboy", 104], ["onibus", 112], ["drone", 92], ["drone_2", 92]],
	[["tambor", 82], ["acaraje", 100], ["coco", 66], ["gaivota", 88], ["gaivota_2", 88]],
	[["mesinha", 88], ["baguetes", 80], ["tonel", 82], ["balao_paris", 104], ["balao_paris_2", 104]],
	[["coluna_caida", 72], ["anfora", 92], ["pizza_carro", 86], ["andorinha", 82], ["andorinha_2", 82]]]
const DECOR := [
	[["p_metro", 190], ["poste_sp", 220], ["palmeira_sp", 230], ["placa_metro", 180]],
	[["p_patinete", 190], ["arvore_sp", 220], ["ponto_onibus", 200], ["predio_sp", 240]],
	[["p_rolima", 160], ["coqueiro", 240], ["casarao", 230], ["fitinhas", 220]],
	[["p_bateau", 180], ["poste_paris", 220], ["ponte", 170], ["flores", 180]],
	[["p_lambreta", 190], ["cipreste", 250], ["coluna_roma", 220], ["estatua_roma", 210]]]

var img: Image
var rows: Array = []


func _init() -> void:
	img = Image.load_from_file(ProjectSettings.globalize_path(SHEET))
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var d := img.get_data()
	for p in range(3, d.size(), 4):
		if d[p] < 24:
			d[p] = 0
	img.set_data(w, img.get_height(), false, Image.FORMAT_RGBA8, d)
	_find_rows(d, w)
	assert(rows.size() == 23, "a folha mudou: faixas = %d" % rows.size())
	for i in 5:
		_back(CITIES[i], _cells(4 * i, 1)[0], KEEP[i], i)
		var boss := _cells(4 * i + 1, 4)
		_boss(BOSSES[i], boss)
		var obs := _cells(4 * i + 2, 5)
		for c in 5:
			_save(obs[c], OBS[i][c][1], "res://cenarios/%s.png" % OBS[i][c][0])
		var dec := _cells(4 * i + 3, 4)
		for c in 4:
			_save(dec[c], DECOR[i][c][1], "res://cenarios/%s.png" % DECOR[i][c][0])
		_strip(CITIES[i], i)
	var thief := _cells(20, 4)
	for q: Image in thief:
		q.flip_x()   # ele foge para a direita
	_frames(thief, 140, "l_guaxinim")
	var cards := _cells(21, 5)
	for c in 5:
		_save(cards[c], 190, "res://cenarios/postal_%s.png" % CITIES[c])
	var lights := _cells(22, 2)
	_save(lights[0], 220, "res://cenarios/sinal_vermelho.png")
	_save(lights[1], 220, "res://cenarios/sinal_verde.png")
	# projeteis dos chefoes que nao usam pedra
	for p in [["cone", "cone"], ["coco", "coco"], ["anfora", "anfora"]]:
		var pic := Image.load_from_file("res://cenarios/%s.png" % p[0])
		_save(pic, 74, "res://chefes/proj_%s.png" % p[1])
	quit()


func _find_rows(d: PackedByteArray, w: int) -> void:
	var start := -1
	for y in img.get_height() + 1:
		var any := false
		if y < img.get_height():
			for x in w:
				if d[(y * w + x) * 4 + 3] > 40:
					any = true
					break
		if any and start < 0:
			start = y
		if not any and start >= 0:
			rows.append([start, y])
			start = -1


## as 'n' pecas de uma faixa, separadas pelos vaos transparentes
func _cells(row: int, n: int) -> Array:
	var band := img.get_region(Rect2i(0, rows[row][0], img.get_width(), rows[row][1] - rows[row][0]))
	var d := band.get_data()
	var w := band.get_width()
	var cols: Array = []
	var s := -1
	var last := -100
	for x in w:
		for y in band.get_height():
			if d[(y * w + x) * 4 + 3] > 40:
				if s < 0:
					s = x
				elif x - last > 30:
					cols.append([s, last + 1])
					s = x
				last = x
				break
	cols.append([s, last + 1])
	assert(cols.size() == n, "faixa %d: %d pecas" % [row, cols.size()])
	var out: Array = []
	for c in cols:
		var q := band.get_region(Rect2i(c[0], 0, c[1] - c[0], band.get_height()))
		out.append(q.get_region(q.get_used_rect()))
	return out


func _save(src: Image, h: int, path: String) -> void:
	var im: Image = src.duplicate()
	var f := float(h) / im.get_height()
	im.resize(maxi(1, roundi(im.get_width() * f)), h, Image.INTERPOLATE_LANCZOS)
	im.save_png(path)


## 4 quadros numa tela comum, com os pes na mesma linha
func _frames(list: Array, h: int, name: String) -> void:
	var mw := 0
	var mh := 0
	for q: Image in list:
		mw = maxi(mw, q.get_width())
		mh = maxi(mh, q.get_height())
	for c in list.size():
		var q: Image = list[c]
		var out := Image.create(mw, mh, false, Image.FORMAT_RGBA8)
		out.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i((mw - q.get_width()) / 2, mh - q.get_height()))
		_save(out, h, "res://cenarios/%s_%d.png" % [name, c])


## folha do chefao: parado, andando, atacando, tonto -> os 6 quadros do jogo e os 4 da fuga
func _boss(id: String, list: Array) -> void:
	var mw := 0
	var mh := 0
	var sum := 0.0
	for q: Image in list:
		mw = maxi(mw, q.get_width())
		mh = maxi(mh, q.get_height())
		sum += sqrt(float(q.get_width() * q.get_height()))
	var f := 290.0 / (sum / 4.0)
	var map := {"idle0": [0, 1.0], "idle1": [0, 1.015], "idle2": [0, 1.03], "windup": [1, 1.0], "throw": [2, 1.0], "hurt": [3, 1.0]}
	for nm in map:
		var q: Image = (list[map[nm][0]] as Image).duplicate()
		var w := roundi(q.get_width() * f)
		var h := roundi(q.get_height() * f * float(map[nm][1]))
		q.resize(w, h, Image.INTERPOLATE_LANCZOS)
		var out := Image.create(roundi(mw * f), roundi(mh * f * 1.03) + 4, false, Image.FORMAT_RGBA8)
		out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i((out.get_width() - w) / 2, out.get_height() - 4 - h))
		out.save_png("res://chefes/%s_%s.png" % [id, nm])
	var run: Array = []   # na fuga ele corre para a direita
	for c in [1, 0, 1, 2]:
		var q: Image = (list[c] as Image).duplicate()
		q.flip_x()
		run.append(q)
	_frames(run, 340, "m_" + id)


## fundo: o panorama sem o piso, um trecho e o seu espelho (emenda perfeita), com o topo esmaecido
func _back(id: String, pan: Image, keep: float, i: int) -> void:
	var q := pan.get_region(Rect2i(0, 0, pan.get_width(), roundi(pan.get_height() * keep)))
	var h := 430
	var w := roundi(q.get_width() * float(h) / q.get_height())
	q.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var out := Image.create(w * 2, h, false, Image.FORMAT_RGBA8)
	out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i.ZERO)
	q.flip_x()
	out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i(w, 0))
	for y in 60:
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			c.a *= float(y) / 60.0
			out.set_pixel(x, y, c)
	out.save_png("res://cenarios/%s_longe.png" % id)
	for part in [["ladeira", 0.0], ["ladeira2", 1.0]]:   # horizontes da descida
		var cut := mini(w, h * 1280 / 300)
		var hill := out.get_region(Rect2i(int(float(w - cut) * float(part[1])), 0, cut, h))
		hill.resize(1280, 300, Image.INTERPOLATE_LANCZOS)
		hill.save_png("res://cenarios/%s_%s.png" % [id, part[0]])
	print(id, " ", out.get_size())


## camada da frente: a mureta e as flores do pe do cenario, que passam mais depressa que o fundo
func _strip(id: String, _i: int) -> void:
	var back := Image.load_from_file("res://cenarios/%s_longe.png" % id)
	var near := back.get_region(Rect2i(0, back.get_height() - 58, back.get_width(), 58))
	for y in near.get_height():
		for x in near.get_width():
			var c := near.get_pixel(x, y)
			var m := c.lerp(Color("eef6ff"), 0.18)
			m.a = c.a * minf(1.0, float(y) / 30.0)
			near.set_pixel(x, y, m)
	near.save_png("res://cenarios/%s_meio.png" % id)
