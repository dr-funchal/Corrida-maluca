extends SceneTree
## Recorta arte-nova/descidas_fundos.png (2 faixas) em cenarios/<nome>_longe.png, com 1280 de largura.
## godot --headless --path . --script tools/recortar_fundos.gd

const NOMES := ["deserto", "espaco"]


func _init() -> void:
	var folha := Image.load_from_file(ProjectSettings.globalize_path("res://arte-nova/descidas_fundos.png"))
	folha.convert(Image.FORMAT_RGBA8)
	var w := folha.get_width()
	var h := folha.get_height() / 2
	for k in 2:
		var q := folha.get_region(Rect2i(0, k * h, w, h))
		var d := q.get_data()
		for p in range(3, d.size(), 4):
			if d[p] < 20:
				d[p] = 0
		q.set_data(w, h, false, Image.FORMAT_RGBA8, d)
		var u := q.get_used_rect()
		q = q.get_region(Rect2i(0, u.position.y, w, u.size.y))
		q.resize(1280, roundi(q.get_height() * 1280.0 / w), Image.INTERPOLATE_LANCZOS)
		q.save_png("res://cenarios/%s_longe.png" % NOMES[k])
		print(NOMES[k], " ", q.get_size())
	quit()
