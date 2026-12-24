extends SceneTree
## Monta mapa/trecho_1..6.png na ordem dos cinco mundos (mais a festa), suavizando as emendas entre vizinhos.
## Uso: godot --headless --path . -s tools/emendar_mapa.gd

const ART := [1, 4, 2, 3, 6, 7]     # mapa/mundo_N.png de cada trecho
const MIX := 90


func _init() -> void:
	var src: Array = []
	for n in ART:
		var im := Image.load_from_file("res://mapa/mundo_%d.png" % n)
		im.convert(Image.FORMAT_RGBA8)
		src.append(im)
	for i in ART.size():
		var im: Image = src[i].duplicate()
		var w := im.get_width()
		for x in MIX:
			var k := 0.5 * (1.0 - smoothstep(0.0, 1.0, float(x) / float(MIX)))
			for y in im.get_height():
				if i > 0:
					im.set_pixel(x, y, src[i].get_pixel(x, y).lerp(src[i - 1].get_pixel(w - 1 - x, y), k))
				if i < ART.size() - 1:
					im.set_pixel(w - 1 - x, y, src[i].get_pixel(w - 1 - x, y).lerp(src[i + 1].get_pixel(x, y), k))
		im.convert(Image.FORMAT_RGB8)
		im.save_png("res://mapa/trecho_%d.png" % (i + 1))
	quit()
