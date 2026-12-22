extends SceneTree
## Reduz as pecas 2x de gerar.py para o tamanho do jogo e grava em cenarios/.
## Uso: godot --headless --path . --script tools/cenarios3d/preparar.gd -- PASTA TEMA
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute("res://cenarios")
	for f in DirAccess.get_files_at(a[0]):
		if not f.ends_with(".png"):
			continue
		var n := f.get_basename()
		var im := Image.load_from_file(a[0] + "/" + f)
		im.convert(Image.FORMAT_RGBA8)
		im.fix_alpha_edges()
		im.resize(im.get_width() / 2, im.get_height() / 2, Image.INTERPOLATE_LANCZOS)
		var dest := "res://cenarios/%s.png" % n
		if a[1] == "icones":   # folhas de 5 icones: recorta cada um pelo nome
			_icons(im, int(n.trim_prefix("folha")))
			continue
		if n == "longe":
			im = im.get_region(Rect2i(0, 0, 1280, 500))   # o resto fica atras das colinas
		if n in ["longe", "meio", "chao"]:
			dest = "res://cenarios/%s_%s.png" % [a[1], n]
		elif a[1] in ["mapa", "final"]:
			dest = "res://mapa/%s.png" % n
		elif n == "proj_rose":
			dest = "res://chefes/proj_rose.png"
		elif a[1] == "fera":
			im = im.get_region(Rect2i(0, 0, im.get_width(), im.get_height() - 14))
			dest = "res://chefes/fera_%s.png" % n
		im.save_png(dest)
		print(n, " ", im.get_size())
	quit()


func _icons(im: Image, i: int) -> void:
	DirAccess.make_dir_recursive_absolute("res://icones")
	var src := FileAccess.get_file_as_string("res://tools/cenarios3d/icones.js")
	var rows: Array = JSON.parse_string(src.get_slice("const FOLHAS = ", 1).get_slice(";", 0).replace("'", "\""))
	for k in rows[i].size():
		im.get_region(Rect2i(k * 256, 0, 256, 256)).save_png("res://icones/%s.png" % rows[i][k])
