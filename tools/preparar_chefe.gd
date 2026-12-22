extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta a folha de poses de um chefao (3 colunas x 2 linhas,
## fundo transparente, olhando para a ESQUERDA) em chefes/<id>_<quadro>.png.
## Ordem: idle0 idle1 idle2 windup throw hurt   (ver ARTES.md, parte 4)
## Uso: godot --headless --path . --script tools/preparar_chefe.gd -- FOLHA ID
## Todos os quadros usam a mesma escala e a mesma linha do chao (o ponto mais baixo).

const NAMES := ["idle0", "idle1", "idle2", "windup", "throw", "hurt"]
const COLS := 3
const ROWS := 2
const TARGET := 300.0   # raiz de (largura x altura) media do chefao, em pixels baked (chefoes largos e altos ficam do mesmo "peso")
const PAD := 4


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 2:
		push_error("argumentos: FOLHA ID")
		quit(1)
		return
	_go(a[0], a[1])
	quit(0)


func _go(src: String, id: String) -> void:
	var img := Image.load_from_file(src)
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var cw := w / COLS
	var ch := h / ROWS
	_clean(d, w, h, cw, ch)
	var boxes: Array = []
	var ground := 0
	var sum_g := 0.0
	for k in 6:
		var r := k / COLS
		var c := k % COLS
		var x0 := w
		var y0 := h
		var x1 := 0
		var y1 := 0
		for y in range(r * ch, (r + 1) * ch):
			for x in range(c * cw, (c + 1) * cw):
				if d[(y * w + x) * 4 + 3] >= 24:
					x0 = mini(x0, x)
					y0 = mini(y0, y)
					x1 = maxi(x1, x)
					y1 = maxi(y1, y)
		boxes.append([x0, y0, x1, y1])
		ground = maxi(ground, y1 - r * ch)
		if k < 3:
			sum_g += sqrt(float(x1 - x0 + 1) * float(y1 - y0 + 1))
	var f := TARGET / (sum_g / 3.0)
	print("fator ", f)
	for k in 6:
		var r := k / COLS
		var c := k % COLS
		var fh := ground + PAD + 1
		var im := _crop(d, w, h, c * cw, r * ch, cw, fh)
		im.resize(int(round(float(cw) * f)), int(round(float(fh) * f)), Image.INTERPOLATE_LANCZOS)
		var path := "res://chefes/%s_%s.png" % [id, NAMES[k]]
		im.save_png(path)
		print("salvo ", path, " ", im.get_width(), "x", im.get_height())


## Remove pontinhos soltos: em cada celula, apaga os pedacos pequenos (< 0,8% do maior).
func _clean(d: PackedByteArray, w: int, h: int, cw: int, ch: int) -> void:
	var comp := PackedInt32Array()
	comp.resize(w * h)
	for r in ROWS:
		for c in COLS:
			var areas: Array = [0]
			var stack := PackedInt32Array()
			for y in range(r * ch, (r + 1) * ch):
				for x in range(c * cw, (c + 1) * cw):
					var i := y * w + x
					if comp[i] != 0 or d[i * 4 + 3] < 24:
						continue
					var id := areas.size()
					areas.append(0)
					comp[i] = id
					stack.append(i)
					while stack.size() > 0:
						var j: int = stack[stack.size() - 1]
						stack.resize(stack.size() - 1)
						areas[id] += 1
						var jx := j % w
						var jy := j / w
						for nb in [[jx - 1, jy], [jx + 1, jy], [jx, jy - 1], [jx, jy + 1]]:
							var nx: int = nb[0]
							var ny: int = nb[1]
							if nx < c * cw or nx >= (c + 1) * cw or ny < r * ch or ny >= (r + 1) * ch:
								continue
							var q := ny * w + nx
							if comp[q] == 0 and d[q * 4 + 3] >= 24:
								comp[q] = id
								stack.append(q)
			var biggest := 0
			for a in areas:
				biggest = maxi(biggest, int(a))
			for y in range(r * ch, (r + 1) * ch):
				for x in range(c * cw, (c + 1) * cw):
					var i := y * w + x
					if comp[i] > 0 and int(areas[comp[i]]) < int(float(biggest) * 0.008):
						d[i * 4 + 3] = 0


func _crop(d: PackedByteArray, w: int, h: int, x0: int, y0: int, fw: int, fh: int) -> Image:
	var out := PackedByteArray()
	out.resize(fw * fh * 4)
	var filled := PackedByteArray()
	filled.resize(fw * fh)
	for y in fh:
		var sy := y0 + y
		if sy >= h:
			continue
		for x in fw:
			var sx := x0 + x
			var i := (sy * w + sx) * 4
			if d[i + 3] >= 24:
				var o := (y * fw + x) * 4
				out[o] = d[i]
				out[o + 1] = d[i + 1]
				out[o + 2] = d[i + 2]
				out[o + 3] = d[i + 3]
				filled[y * fw + x] = 1
	for pass_i in 4:
		var add := PackedInt32Array()
		for y in range(1, fh - 1):
			for x in range(1, fw - 1):
				var i := y * fw + x
				if filled[i] == 0 and (filled[i - 1] == 1 or filled[i + 1] == 1 or filled[i - fw] == 1 or filled[i + fw] == 1):
					add.append(i)
		for i in add:
			var s := i - 1
			if filled[s] != 1:
				s = i + 1
				if filled[s] != 1:
					s = i - fw
					if filled[s] != 1:
						s = i + fw
			out[i * 4] = out[s * 4]
			out[i * 4 + 1] = out[s * 4 + 1]
			out[i * 4 + 2] = out[s * 4 + 2]
		for i in add:
			filled[i] = 1
	return Image.create_from_data(fw, fh, false, Image.FORMAT_RGBA8, out)
