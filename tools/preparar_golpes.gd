extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta as folhas de golpes e de agachar montado.
##   golpes:   3 colunas (cima, baixo, poder) x 1 linha por heroi  -> personagens/PREFIXO_cima.png ...
##   agachado: 2 x 2, um heroi por quadro                          -> montaria/PREFIXO_mduck.png
## Uso: godot --headless --path . --script tools/preparar_golpes.gd -- golpes FOLHA a,g,b,t
##      godot --headless --path . --script tools/preparar_golpes.gd -- agachado FOLHA a,g,b,t

const ALPHA := 24
const PAD := 4
const FATOR := 1.15        # deixa o heroi do mesmo tamanho das outras poses
const LARGURA := 560.0     # largura final do heroi deitado na montaria


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 3:
		push_error("argumentos: golpes|agachado FOLHA PREFIXOS")
		quit(1)
		return
	var img := Image.load_from_file(a[1])
	img.convert(Image.FORMAT_RGBA8)
	var pre := a[2].split(",")
	var cols := 3 if a[0] == "golpes" else 2
	var rows := pre.size() if a[0] == "golpes" else ceili(pre.size() / 2.0)
	var cw := img.get_width() / cols
	var ch := img.get_height() / rows
	for r in rows:
		for c in cols:
			var cut := _clean(img.get_region(Rect2i(c * cw, r * ch, cw, ch)))
			var path := ""
			var f := FATOR
			if a[0] == "golpes":
				path = "res://personagens/%s_%s.png" % [pre[r], ["cima", "baixo", "poder"][c]]
			else:
				path = "res://montaria/%s_mduck.png" % pre[r * cols + c]
				f = LARGURA / float(cut.get_width())
			cut.fix_alpha_edges()
			cut.resize(roundi(cut.get_width() * f), roundi(cut.get_height() * f), Image.INTERPOLATE_LANCZOS)
			cut.save_png(path)
			print(path, " ", cut.get_size())
	quit(0)


## Fica so com a maior mancha (tira a poeira quase invisivel em volta) e corta rente.
func _clean(im: Image) -> Image:
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	var tag := PackedInt32Array()
	tag.resize(w * h)
	var best := 0
	var best_n := 0
	var id := 0
	for s in w * h:
		if tag[s] != 0 or d[s * 4 + 3] < ALPHA:
			continue
		id += 1
		tag[s] = id
		var todo := PackedInt32Array([s])
		var n := 0
		while n < todo.size():
			var i := todo[n]
			n += 1
			var x := i % w
			for j in [i - 1 if x > 0 else -1, i + 1 if x < w - 1 else -1, i - w, i + w]:
				if j >= 0 and j < w * h and tag[j] == 0 and d[j * 4 + 3] >= ALPHA:
					tag[j] = id
					todo.append(j)
		if n > best_n:
			best_n = n
			best = id
	for i in w * h:
		if tag[i] != best:
			d[i * 4 + 3] = 0
	var out := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d)
	var box := out.get_used_rect().grow(PAD).intersection(Rect2i(0, 0, w, h))
	return out.get_region(box)
