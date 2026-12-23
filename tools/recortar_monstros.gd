extends SceneTree
## Recorta arte-nova/monstros_correndo.png (7 monstros x 4 quadros) em cenarios/m_<id>_<quadro>.png.
## Os 4 quadros de cada monstro usam o mesmo recorte, para nao tremer na animacao.
## godot --headless --path . --script tools/recortar_monstros.gd

const IDS := ["robo", "dragao", "golem", "fera", "bola", "mansao", "tv"]
const ALTURA := 440          # pixels de cada quadro salvo


func _init() -> void:
	var folha := Image.load_from_file(ProjectSettings.globalize_path("res://arte-nova/monstros_correndo.png"))
	folha.convert(Image.FORMAT_RGBA8)
	var cw := folha.get_width() / 4
	var ch := folha.get_height() / IDS.size()
	for r in IDS.size():
		var quadros: Array = []
		var uniao := Rect2i()
		for c in 4:
			var q := folha.get_region(Rect2i(c * cw, r * ch, cw, ch))
			var d := q.get_data()
			for p in range(3, d.size(), 4):   # tira a poeira quase invisivel
				if d[p] < 12:
					d[p] = 0
			q.set_data(cw, ch, false, Image.FORMAT_RGBA8, d)
			var u := q.get_used_rect()
			if u.position.x == 0 or u.position.y == 0 or u.end.x == cw or u.end.y == ch:
				print("ENCOSTA NA BORDA: ", IDS[r], " ", c, " ", u)
			uniao = u if c == 0 else uniao.merge(u)
			quadros.append(q)
		for c in 4:
			var q: Image = quadros[c].get_region(uniao)
			q.resize(roundi(q.get_width() * ALTURA / float(q.get_height())), ALTURA, Image.INTERPOLATE_LANCZOS)
			q.save_png("res://cenarios/m_%s_%d.png" % [IDS[r], c])
		print(IDS[r], " ", uniao.size)
	quit()
