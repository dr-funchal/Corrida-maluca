extends SceneTree
## Ferramenta (so para o desenvolvimento): monta os trechos do mapa (mapa/mundo_N.png, 720x720) com a terra de uma
## folha e a estrada de outra (as duas com 3x2 quadros iguais), misturando as bordas para nao aparecer emenda.
## Uso: godot --headless --path . --script tools/preparar_mapa.gd -- arte-nova/mapa_terra.png arte-nova/mapa_estrada.png
## Mundo novo: acrescente o quadro dele em ORDER (na posicao em que aparece no mapa) e rode de novo.

const S := 512
const MIX := 20                          # largura da mistura de cada lado da emenda
## centro da estrada em cada quadro (o ultimo termina na praca e nao precisa)
const CURVE := [[0, 257], [48, 260], [95, 275], [137, 287], [180, 286], [222, 275], [262, 250], [300, 231], [345, 226], [389, 232], [440, 247], [485, 256], [512, 257]]
const ORDER := [0, 1, 2, 3, 4, 5]        # quadros da folha, da esquerda para a direita no mapa


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var land := _load(a[0])
	var road := _load(a[1])
	var tiles: Array = []
	for q in ORDER:
		tiles.append(_tile(land, q))
	for i in ORDER.size():
		var im: Image = tiles[i].duplicate()
		for x in MIX:
			var k := 0.5 * (1.0 - smoothstep(0.0, 1.0, float(x) / float(MIX)))
			for y in S:   # a borda recebe o vizinho espelhado: na emenda os dois lados ficam iguais
				if i > 0:
					im.set_pixel(x, y, tiles[i].get_pixel(x, y).lerp(tiles[i - 1].get_pixel(S - 1 - x, y), k))
				if i < ORDER.size() - 1:
					im.set_pixel(S - 1 - x, y, tiles[i].get_pixel(S - 1 - x, y).lerp(tiles[i + 1].get_pixel(x, y), k))
		_lay_road(im, _tile(road, ORDER[i]), ORDER[i] != 5)
		im.resize(720, 720, Image.INTERPOLATE_LANCZOS)
		im.convert(Image.FORMAT_RGB8)
		im.save_png("res://mapa/mundo_%d.png" % (i + 1))
	print("mapa pronto: ", ORDER.size(), " trechos")
	quit()


func _load(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im


func _tile(im: Image, q: int) -> Image:
	return im.get_region(Rect2i(q % 3 * S, q / 3 * S, S, S))


## A estrada e tudo que nao e verde na faixa do meio, ligado a ela; a estrela dourada vem junto.
func _center(x: int) -> float:
	for i in CURVE.size() - 1:
		if x <= CURVE[i + 1][0]:
			return lerpf(CURVE[i][1], CURVE[i + 1][1], float(x - CURVE[i][0]) / float(CURVE[i + 1][0] - CURVE[i][0]))
	return 257.0


func _lay_road(on: Image, src: Image, curved: bool) -> void:
	var y0 := 188
	var y1 := 368
	var mask := PackedFloat32Array()
	mask.resize(S * S)
	for seed_p in [Vector2i(95, 270), Vector2i(450, 312), Vector2i(423, 337)]:
		var todo: Array[Vector2i] = [seed_p]
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			if p.x < 0 or p.x >= S or p.y < y0 or p.y >= y1 or mask[p.y * S + p.x] > 0.0:
				continue
			if curved and absf(float(p.y) - _center(p.x)) > 37.0 and Vector2(p).distance_to(Vector2(450, 309)) > 40.0:
				continue
			var c := src.get_pixelv(p)
			if c.r < c.g * 1.02 or c.r < 0.30:   # grama
				continue
			mask[p.y * S + p.x] = 1.0
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				todo.append(p + d)
	for y in range(y0, y1):
		for x in S:
			var m := 0.0
			for d in [[0, 0, 0.4], [1, 0, 0.15], [-1, 0, 0.15], [0, 1, 0.15], [0, -1, 0.15]]:
				m += mask[y * S + clampi(x + d[0], 0, S - 1)] * d[2] if d[1] == 0 else mask[(y + d[1]) * S + x] * d[2]
			# sombra leve embaixo da estrada
			var sh := maxf(mask[(y - 4) * S + x], mask[(y - 7) * S + x] * 0.6)
			var base := on.get_pixel(x, y)
			base = base.lerp(Color(base.r * 0.55, base.g * 0.6, base.b * 0.5), sh * 0.7)
			on.set_pixel(x, y, base.lerp(src.get_pixel(x, y), m))
