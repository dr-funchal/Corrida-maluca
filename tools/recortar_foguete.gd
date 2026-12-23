extends SceneTree
## Ferramenta (so para o desenvolvimento): tira da folha com todas as poses (7 x 16 espacos) a pose sentada do foguete.
## Uso: godot --headless --path . --script tools/recortar_foguete.gd -- FOLHA      -> personagens/PREFIXO_foguete.png
const CELL := 161
const WHERE := {"a": Vector2i(2, 1), "g": Vector2i(2, 5), "b": Vector2i(1, 9), "t": Vector2i(1, 13)}
const TALL := {"a": 205, "g": 195, "b": 215, "t": 215}   # altura final (as outras poses tem uns 247 em pe)

func _init() -> void:
	var sheet := Image.load_from_file(OS.get_cmdline_user_args()[0])
	sheet.convert(Image.FORMAT_RGBA8)
	for pre in WHERE:
		var im := sheet.get_region(Rect2i(WHERE[pre] * CELL, Vector2i(CELL, CELL)))
		_keep_biggest(im)
		im = im.get_region(im.get_used_rect())
		print(pre, " ", im.get_size())
		im.fix_alpha_edges()
		im.resize(roundi(im.get_width() * float(TALL[pre]) / im.get_height()), TALL[pre], Image.INTERPOLATE_LANCZOS)
		im.save_png("res://personagens/%s_foguete.png" % pre)
	quit()

## Apaga o que nao faz parte do corpo (sujeira e pedacos do espaco vizinho).
func _keep_biggest(im: Image) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var seen := {}
	var best: Array = []
	for y in h:
		for x in w:
			var p := Vector2i(x, y)
			if seen.has(p) or im.get_pixelv(p).a < 0.08:
				continue
			var part: Array = [p]
			seen[p] = true
			var i := 0
			while i < part.size():
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
					var q: Vector2i = part[i] + d
					if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and not seen.has(q) and im.get_pixelv(q).a >= 0.08:
						seen[q] = true
						part.append(q)
				i += 1
			if part.size() > best.size():
				best = part
	var keep := {}
	for p in best:
		keep[p] = true
	for y in h:
		for x in w:
			if not keep.has(Vector2i(x, y)):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
