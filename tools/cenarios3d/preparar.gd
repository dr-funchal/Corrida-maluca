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
		if n == "longe":
			im = im.get_region(Rect2i(0, 0, 1280, 500))   # o resto fica atras das colinas
		if n in ["longe", "meio", "chao"]:
			dest = "res://cenarios/%s_%s.png" % [a[1], n]
		elif a[1] == "mapa":
			dest = "res://mapa/%s.png" % n
		elif n == "proj_rose":
			dest = "res://chefes/proj_rose.png"
		elif a[1] == "fera":
			im = im.get_region(Rect2i(0, 0, im.get_width(), im.get_height() - 14))
			dest = "res://chefes/fera_%s.png" % n
		im.save_png(dest)
		print(n, " ", im.get_size())
	quit()
