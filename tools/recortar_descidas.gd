extends SceneTree
## Recorta arte-nova/descidas_pecas.png (4 temas x 6 pecas) em cenarios/p_<nome>.png.
## godot --headless --path . --script tools/recortar_descidas.gd

const NOMES := [
	["prancha", "cacto", "escorpiao", "vaso", "novelo", "palmeira"],
	["dragaobarco", "carpa", "porcelana", "tambor", "lotus", "pagode"],
	["bandeja", "hamburguer", "milkshake", "almondega", "ketchup", "panquecas"],
	["disco", "asteroide", "alien", "satelite", "cometa", "planeta"]]


func _init() -> void:
	var folha := Image.load_from_file(ProjectSettings.globalize_path("res://arte-nova/descidas_pecas.png"))
	folha.convert(Image.FORMAT_RGBA8)
	var cw := folha.get_width() / 6
	var ch := folha.get_height() / 4
	for r in 4:
		for c in 6:
			var q := folha.get_region(Rect2i(c * cw, r * ch, cw, ch))
			var d := q.get_data()
			for p in range(3, d.size(), 4):
				if d[p] < 20:
					d[p] = 0
			q.set_data(cw, ch, false, Image.FORMAT_RGBA8, d)
			var u := q.get_used_rect()
			if u.position.x == 0 or u.position.y == 0 or u.end.x == cw or u.end.y == ch:
				print("ENCOSTA NA BORDA: ", NOMES[r][c], " ", u)
			q.get_region(u).save_png("res://cenarios/p_%s.png" % NOMES[r][c])
			print(NOMES[r][c], " ", u.size)
	quit()
