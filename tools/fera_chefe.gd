extends SceneTree
## Ferramenta (so para o desenvolvimento): a Fera da luta usa o mesmo desenho da Fera que persegue.
## Espelha cenarios/m_fera_0..3.png (virada para a esquerda) nos quadros chefes/fera_*.png.
## Uso: godot --headless --path . --script tools/fera_chefe.gd

## quadro do chefao: [quadro da corrida, esticada na altura (respiracao)]
const MAP := {"idle0": [0, 1.0], "idle1": [0, 1.015], "idle2": [0, 1.03],
	"windup": [1, 1.0], "throw": [2, 1.0], "hurt": [3, 1.0]}
const SIZE := 0.78   # mesma presenca na tela dos outros chefoes
const PAD := 4


func _init() -> void:
	var ground := 0
	for k in 4:
		ground = maxi(ground, _load(k).get_used_rect().end.y)
	for nm in MAP:
		var im := _load(MAP[nm][0])
		im.flip_x()
		var w := int(round(im.get_width() * SIZE))
		var feet := int(round(ground * SIZE))
		var h := int(round(im.get_height() * SIZE * float(MAP[nm][1])))
		im.resize(w, h, Image.INTERPOLATE_LANCZOS)
		var fh := int(round(feet * 1.03)) + PAD
		var out := Image.create(w, fh, false, Image.FORMAT_RGBA8)
		# os pes ficam na mesma linha em todos os quadros
		var y := feet * float(MAP[nm][1])
		out.blit_rect(im, Rect2i(0, 0, w, int(y)), Vector2i(0, fh - PAD - int(y)))
		out.save_png("res://chefes/fera_%s.png" % nm)
		print(nm, " ", out.get_size())
	quit()


func _load(k: int) -> Image:
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://cenarios/m_fera_%d.png" % k))
	im.convert(Image.FORMAT_RGBA8)
	return im
