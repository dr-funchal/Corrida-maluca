extends SceneTree
## Monta o trecho do mapa do Mundo das Cidades (mapa/mundo_6.png): a estrada do mundo_1 com as cidades em cima
## e embaixo. A Festa Final passa a ser o mundo_7. Rodar uma vez, depois de recortar_cidades.gd.
## Uso: godot --headless --path . --script tools/mapa_cidades.gd

const T := 720


func _init() -> void:
	if not FileAccess.file_exists("res://mapa/mundo_7.png"):
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://mapa/mundo_6.png"), ProjectSettings.globalize_path("res://mapa/mundo_7.png"))
	var map := Image.load_from_file("res://mapa/mundo_1.png")
	map.convert(Image.FORMAT_RGBA8)
	# ceu: a Paulista, com Paris e Roma nos cantos
	_back(map, "paulista", Rect2i(200, 0, 1300, 430), Rect2i(0, 0, 720, 240), 190.0, 250.0)
	_put(map, "res://cenarios/coluna_roma.png", Vector2i(660, 270), 130)
	_put(map, "res://cenarios/poste_paris.png", Vector2i(55, 275), 130)
	for d in [["casarao", 70, 610, 150], ["coqueiro", 175, 640, 190], ["ponte", 290, 640, 100], ["flores", 405, 600, 100],
			["palmeira_sp", 505, 690, 170], ["cipreste", 700, 640, 190], ["fitinhas", 70, 715, 120], ["pipoca", 320, 712, 90], ["p_bateau", 600, 715, 90]]:
		_put(map, "res://cenarios/%s.png" % d[0], Vector2i(d[1], d[2]), d[3])
	# emendas macias com os trechos vizinhos (mesma estrada, borda espelhada)
	var left := Image.load_from_file("res://mapa/mundo_5.png")
	var right := Image.load_from_file("res://mapa/mundo_7.png")
	left.convert(Image.FORMAT_RGBA8)
	right.convert(Image.FORMAT_RGBA8)
	for x in 70:
		var k := 1.0 - smoothstep(0.0, 1.0, float(x) / 70.0)
		for y in T:
			map.set_pixel(x, y, map.get_pixel(x, y).lerp(left.get_pixel(T - 1 - x, y), k))
			map.set_pixel(T - 1 - x, y, map.get_pixel(T - 1 - x, y).lerp(right.get_pixel(x, y), k))
	map.convert(Image.FORMAT_RGB8)
	map.save_png("res://mapa/mundo_6.png")
	quit()


func _back(map: Image, id: String, from: Rect2i, to: Rect2i, fade0: float, fade1: float) -> void:
	var q := Image.load_from_file("res://cenarios/%s_longe.png" % id).get_region(from)
	q.convert(Image.FORMAT_RGBA8)
	q.resize(to.size.x, to.size.y, Image.INTERPOLATE_LANCZOS)
	for y in to.size.y:
		var k := 1.0 - smoothstep(fade0, fade1, float(y))
		for x in to.size.x:
			var c := q.get_pixel(x, y)
			map.set_pixel(x, y, map.get_pixel(x, y).lerp(Color(c, 1.0), k * c.a))


## enfeite com os pes em 'feet'
func _put(map: Image, path: String, feet: Vector2i, h: int) -> void:
	var p := Image.load_from_file(path)
	p.convert(Image.FORMAT_RGBA8)
	p.resize(roundi(p.get_width() * float(h) / p.get_height()), h, Image.INTERPOLATE_LANCZOS)
	map.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), feet - Vector2i(p.get_width() / 2, h))
