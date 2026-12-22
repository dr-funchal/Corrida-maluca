extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta a folha de projeteis (3 icones em fila, fundo transparente)
## em chefes/proj_rock.png, proj_energy.png e proj_fire.png (100 px de lado maior).
## Uso: godot --headless --path . --script tools/preparar_projeteis.gd -- FOLHA

const NAMES := ["rock", "energy", "fire"]
const SIZE := 100


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.is_empty():
		push_error("argumento: FOLHA")
		quit(1)
		return
	var img := Image.load_from_file(a[0])
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var cw := w / 3
	for k in 3:
		var cell := Image.create(cw, h, false, Image.FORMAT_RGBA8)
		cell.blit_rect(img, Rect2i(k * cw, 0, cw, h), Vector2i(0, 0))
		var used := cell.get_used_rect()
		var im := cell.get_region(used)
		var sc := float(SIZE) / float(maxi(im.get_width(), im.get_height()))
		im.resize(maxi(1, int(round(float(im.get_width()) * sc))), maxi(1, int(round(float(im.get_height()) * sc))), Image.INTERPOLATE_LANCZOS)
		var path := "res://chefes/proj_%s.png" % NAMES[k]
		im.save_png(path)
		print("salvo ", path, " ", im.get_width(), "x", im.get_height())
	quit(0)
