extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta a folha de elementos dos modos (voo, fuga e descida).
## Uso: godot --headless --path . --script tools/recortar_modos.gd -- arte-nova/elementos_modos.png
## Os herois vistos de costas vao para personagens/ (fora do GitHub); o resto, para cenarios/.

const PIECES := {
	"personagens/tras_1": [20, 29, 250, 244], "personagens/tras_0": [293, 44, 195, 229],
	"personagens/tras_3": [512, 18, 260, 258], "personagens/tras_2": [796, 23, 238, 252],
	"cenarios/argola": [1060, 18, 205, 245], "cenarios/raio": [1280, 33, 240, 228],
	"cenarios/bolaneve": [18, 336, 398, 378], "cenarios/portao": [451, 285, 461, 418],
	"cenarios/foguete": [1028, 320, 451, 169], "cenarios/grade": [957, 522, 226, 174],
	"cenarios/rampa": [1225, 534, 286, 161], "cenarios/tras_treno": [34, 799, 224, 190],
	"cenarios/tras_boia": [276, 831, 243, 132], "cenarios/tras_nuvem": [539, 807, 268, 169],
	"cenarios/lado_neve": [823, 729, 211, 271], "cenarios/lado_rio": [1061, 736, 204, 256],
	"cenarios/lado_ceu": [1306, 734, 196, 261],
}


func _init() -> void:
	var sheet := Image.load_from_file(OS.get_cmdline_user_args()[0])
	sheet.convert(Image.FORMAT_RGBA8)
	for path in PIECES:
		var r: Array = PIECES[path]
		var im := sheet.get_region(Rect2i(r[0], r[1], r[2], r[3]).grow(3).intersection(Rect2i(Vector2i.ZERO, sheet.get_size())))
		for y in im.get_height():   # tira o halo fraco, que apareceria como um retangulo
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				c.a = clampf((c.a - 0.12) / 0.86, 0.0, 1.0)
				im.set_pixel(x, y, c)
		if path.ends_with("argola"):
			im = _upright(im)
		elif path.ends_with("foguete"):
			im.resize(300, 300 * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS)
		im.fix_alpha_edges()
		im.save_png("res://%s.png" % path)
		print(path, " ", im.get_size())
	_front("tras_boia", func(p: Vector2) -> float:
		var u := (p.x - 124.0) / 124.0
		return p.y - 58.0 + 13.0 * minf(u * u * 6.0, 1.0) + 6.0 * u * u)
	_front("tras_nuvem", func(p: Vector2) -> float:   # so as bolas de nuvem, sem o encosto
		var d := p.y - 127.0
		for c in [[58, 108, 34], [22, 94, 21], [119, 127, 23], [163, 127, 25], [215, 105, 32], [250, 91, 21]]:
			d = maxf(d, float(c[2]) - p.distance_to(Vector2(c[0], c[1])))
		return d)
	quit()


## Parte da frente do assento (onde 'inside' e positivo), desenhada por cima do heroi: ele fica sentado dentro.
func _front(name: String, inside: Callable) -> void:
	var im := Image.load_from_file("res://cenarios/%s.png" % name)
	im.convert(Image.FORMAT_RGBA8)
	for x in im.get_width():
		for y in im.get_height():
			var c := im.get_pixel(x, y)
			c.a *= clampf(float(inside.call(Vector2(x, y))) + 0.5, 0.0, 1.0)
			im.set_pixel(x, y, c)
	im.fix_alpha_edges()
	im.save_png("res://cenarios/%s_frente.png" % name)


## A argola veio inclinada: gira ate o eixo maior ficar em pe (o heroi atravessa na horizontal).
func _upright(im: Image) -> Image:
	var m := Vector2.ZERO
	var n := 0.0
	for y in im.get_height():
		for x in im.get_width():
			var a := im.get_pixel(x, y).a
			m += Vector2(x, y) * a
			n += a
	m /= n
	var xx := 0.0
	var yy := 0.0
	var xy := 0.0
	for y in im.get_height():
		for x in im.get_width():
			var a := im.get_pixel(x, y).a
			var d := Vector2(x, y) - m
			xx += d.x * d.x * a
			yy += d.y * d.y * a
			xy += d.x * d.y * a
	var ang := 0.5 * atan2(2.0 * xy, xx - yy) + PI * 0.5   # do eixo maior ate a vertical
	if ang > PI * 0.5:
		ang -= PI
	var out := Image.create(320, 320, false, Image.FORMAT_RGBA8)
	for y in 320:
		for x in 320:
			var p := (Vector2(x, y) - Vector2(160, 160)).rotated(ang) + m
			if p.x >= 0.0 and p.y >= 0.0 and p.x < im.get_width() - 1 and p.y < im.get_height() - 1:
				var i := Vector2i(p)
				var f := p - Vector2(i)
				var a := im.get_pixelv(i)
				var b := im.get_pixel(i.x + 1, i.y)
				var c := im.get_pixel(i.x, i.y + 1)
				var d := im.get_pixel(i.x + 1, i.y + 1)
				out.set_pixel(x, y, a.lerp(b, f.x).lerp(c.lerp(d, f.x), f.y))
	print("argola girada ", rad_to_deg(ang))
	return out.get_region(out.get_used_rect())
