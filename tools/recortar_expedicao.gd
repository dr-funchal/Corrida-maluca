extends SceneTree
## Recorta arte-nova/expedicao.png (fases 21 a 24): chefoes, ladroes, obstaculos, canhoes, veiculos e fundos.
## Uso: godot --headless --path . --script tools/recortar_expedicao.gd

const SHEET := "res://arte-nova/expedicao.png"
## limites das linhas da folha (numa escala de 2000 de altura)
const ROWS := [0, 72, 142, 215, 287, 355, 431, 502, 575, 646, 716, 785, 857, 928, 1000, 1072, 1144, 1214, 1286, 1355, 1428, 1500, 1573]
const BOSSES := ["caveira", "polvo", "rex", "guardiao"]
const PROJ := ["bala", "tinta", "lava", "bloco"]
const THIEVES := ["papagaio", "peixe", "filhote", "macaco", "raposa", "pinguim", "pandav"]
const THIEF_H := [130, 125, 140, 145, 135, 135, 135]
## [id, altura do desenho no jogo] ("" = ignora)
const OBS := [
	[["barril", 84], ["bautesouro", 90], ["ancora", 110], ["balas", 80], ["carangueijo", 74], ["papagaio_voa", 90]],
	[["ostra", 84], ["coral", 106], ["ourico_mar", 84], ["baiacu", 82], ["aguaviva", 110], ["eremita", 84]],
	[["tronco", 72], ["ovo", 108], ["ninho", 80], ["pedralava", 80], ["planta", 112], ["ptero_voa", 92]],
	[["pedrarolante", 82], ["coluna", 108], ["vaso_antigo", 100], ["tocha", 112], ["cobra", 94], ["morcego_voa", 86]]]
const TOOLS := [["canhao_agua", 110], ["canhao_bolas", 110], ["jato", 60], ["bolinha", 44], ["balao", 100], ["alvo", 90], ["fruta", 100], ["tocha_apagada", 100]]
const HATS := [["ex_chapeu_frente", 90], ["ex_chapeu_lado", 90], ["chicote", 80], ["chicote_longo", 60]]
const RIDES := [["p_barco", 200], ["p_tartaruga", 160], ["p_carrinho", 180]]
const RIVER := [["p_rocha", 150], ["p_barril", 150], ["p_redemoinho", 140], ["p_toco", 150], ["p_coral", 160], ["p_ancora", 160], ["p_medusa", 170], ["p_concha", 150]]
const MINE := [["p_minerio", 150], ["p_viga", 140], ["p_quebrado", 160], ["p_estalagmite", 170]]
## fundos: [id, topo, base] na escala de 2000
const BACKS := [["piratas", 1576, 1674], ["mar", 1683, 1781], ["dinos", 1790, 1888], ["templo", 1897, 1998]]

var img: Image
var k := 1.0


func _init() -> void:
	img = Image.load_from_file(ProjectSettings.globalize_path(SHEET))
	img.convert(Image.FORMAT_RGBA8)
	k = img.get_height() / 2000.0
	var d := img.get_data()
	for p in range(3, int(1573 * k) * img.get_width() * 4, 4):
		if d[p] < 24:
			d[p] = 0
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	for b in 4:
		_boss(b)
	for c in 4:
		_save(_cell(4, c, 4), 74, "res://chefes/proj_%s.png" % PROJ[c])
	for t in THIEVES.size():
		_frames(5 + t, THIEF_H[t], "l_" + THIEVES[t])
	_frames(12, 320, "m_rex")
	for r in 4:
		for c in 6:
			_save(_cell(13 + r, c, 6), OBS[r][c][1], "res://cenarios/%s.png" % OBS[r][c][0])
	for c in 8:
		_save(_cell(17, c, 8), TOOLS[c][1], "res://cenarios/%s.png" % TOOLS[c][0])
	for c in 4:
		_save(_cell(18, c, 4), HATS[c][1], "res://cenarios/%s.png" % HATS[c][0])
	for c in 3:
		_save(_cell(19, c, 3), RIDES[c][1], "res://cenarios/%s.png" % RIDES[c][0])
	for c in 8:
		_save(_cell(20, c, 8), RIVER[c][1], "res://cenarios/%s.png" % RIVER[c][0])
	for c in 4:
		_save(_cell(21, c, 4), MINE[c][1], "res://cenarios/%s.png" % MINE[c][0])
	for b in BACKS:
		_back(b[0], int(b[1] * k), int(b[2] * k))
	# na folha estas pecas olham para o lado errado: os bichos tem de olhar para o personagem (esquerda)
	# e os canhoes, atirar para a direita
	for nm in ["cobra", "papagaio_voa", "ptero_voa", "eremita", "planta", "morcego_voa", "aguaviva", "baiacu", "canhao_agua", "canhao_bolas"]:
		var path := "res://cenarios/%s.png" % nm
		var pic := Image.load_from_file(path)
		pic.flip_x()
		pic.save_png(path)
	quit()


func _cell(row: int, col: int, cols: int) -> Image:
	var w := img.get_width() / cols
	var y0 := int(ROWS[row] * k)
	var y1 := int(ROWS[row + 1] * k)
	var q := img.get_region(Rect2i(col * w, y0, w, y1 - y0))
	var u := q.get_used_rect()
	if u.position.x == 0 or u.position.y == 0 or u.end.x == w or u.end.y == y1 - y0:
		print("ENCOSTA: linha ", row, " coluna ", col, " ", u, " de ", Vector2i(w, y1 - y0))
	return q.get_region(u)


func _save(im: Image, h: int, path: String) -> void:
	var f := float(h) / im.get_height()
	im.resize(maxi(1, roundi(im.get_width() * f)), h, Image.INTERPOLATE_LANCZOS)
	im.save_png(path)


## 4 quadros numa tela comum, com os pes na mesma linha; 'h' e a altura do maior quadro
func _frames(row: int, h: int, name: String) -> void:
	var list: Array = []
	var mw := 0
	var mh := 0
	for c in 4:
		var q := _cell(row, c, 4)
		list.append(q)
		mw = maxi(mw, q.get_width())
		mh = maxi(mh, q.get_height())
	for c in 4:
		var q: Image = list[c]
		var out := Image.create(mw, mh, false, Image.FORMAT_RGBA8)
		out.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i((mw - q.get_width()) / 2, mh - q.get_height()))
		_save(out, h, "res://cenarios/%s_%d.png" % [name, c])


## folha do chefao: parado, preparando, atacando, atingido -> os 6 quadros do jogo
func _boss(b: int) -> void:
	var list: Array = []
	var mw := 0
	var mh := 0
	var sum := 0.0
	for c in 4:
		var q := _cell(b, c, 4)
		list.append(q)
		mw = maxi(mw, q.get_width())
		mh = maxi(mh, q.get_height())
		sum += sqrt(float(q.get_width() * q.get_height()))
	var f := 300.0 / (sum / 4.0)
	var map := {"idle0": [0, 1.0], "idle1": [0, 1.015], "idle2": [0, 1.03], "windup": [1, 1.0], "throw": [2, 1.0], "hurt": [3, 1.0]}
	for nm in map:
		var q: Image = (list[map[nm][0]] as Image).duplicate()
		var w := roundi(q.get_width() * f)
		var h := roundi(q.get_height() * f * float(map[nm][1]))
		q.resize(w, h, Image.INTERPOLATE_LANCZOS)
		var out := Image.create(roundi(mw * f), roundi(mh * f * 1.03) + 4, false, Image.FORMAT_RGBA8)
		out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i((out.get_width() - w) / 2, out.get_height() - 4 - h))
		out.save_png("res://chefes/%s_%s.png" % [BOSSES[b], nm])


## faixa de fundo: um trecho e o seu espelho (emenda perfeita), com o ceu do topo esmaecido
func _back(id: String, y0: int, y1: int) -> void:
	var q := img.get_region(Rect2i(0, y0, 1536, y1 - y0))
	var h := 390
	var w := roundi(q.get_width() * float(h) / q.get_height())
	w = mini(w, 2040)
	q.resize(w, h, Image.INTERPOLATE_LANCZOS)
	var out := Image.create(w * 2, h, false, Image.FORMAT_RGBA8)
	out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i.ZERO)
	q.flip_x()
	out.blit_rect(q, Rect2i(0, 0, w, h), Vector2i(w, 0))
	for y in 70:
		for x in out.get_width():
			var c := out.get_pixel(x, y)
			c.a *= float(y) / 70.0
			out.set_pixel(x, y, c)
	out.save_png("res://cenarios/%s_longe.png" % id)
	# camada da frente (ondas, corais, plantas): anda mais depressa e da a sensacao de movimento
	var mist: Color = {"piratas": Color("dff6ff"), "mar": Color("7fe0f0"), "dinos": Color("ffe9c0"), "templo": Color("fff0c0")}[id]
	var near := out.get_region(Rect2i(0, h - 72, out.get_width(), 72))
	for y in near.get_height():
		for x in near.get_width():
			var c := near.get_pixel(x, y)
			var m := c.lerp(mist, 0.24)
			m.a = c.a * minf(1.0, float(y) / 40.0)
			near.set_pixel(x, y, m)
	near.save_png("res://cenarios/%s_meio.png" % id)
	var hill := out.get_region(Rect2i(0, 0, mini(out.get_width(), h * 1280 / 300), h))
	hill.resize(1280, 300, Image.INTERPOLATE_LANCZOS)   # horizonte das descidas
	hill.save_png("res://cenarios/%s_ladeira.png" % id)
	var cut := mini(out.get_width(), h * 1280 / 300)   # o meio da faixa, para o 2o trecho da descida
	var hill2 := out.get_region(Rect2i((out.get_width() - cut) / 2, 0, cut, h))
	hill2.resize(1280, 300, Image.INTERPOLATE_LANCZOS)
	hill2.save_png("res://cenarios/%s_ladeira2.png" % id)
	print(id, " ", out.get_size())
# roupa de explorador: depois de recortar, copie para onde o guarda-roupa procura:
#   ex_chapeu_frente -> icones/explorador.png, ex_chapeu_lado -> cenarios/v_explorador.png, chicote -> icones/chicote.png
