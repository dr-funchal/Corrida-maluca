extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta uma folha de ciclo de corrida
## (4 colunas x 2 linhas, fundo liso) em quadros PNG com fundo transparente.
## Uso: godot --headless --path . --script tools/preparar_corrida.gd -- FOLHA PREFIXO
## Gera PREFIX0.png, PREFIX1.png ... (linhas repetidas sao ignoradas).

const COLS := 4
const ROWS := 2
const RUN_H := 232.0  # altura final do personagem correndo, na mesma escala das outras poses


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 2:
		push_error("argumentos: FOLHA PREFIXO")
		quit(1)
		return
	_go(a[0], a[1])
	quit(0)


func _dist2(d: PackedByteArray, i: int, r: int, g: int, b: int) -> int:
	var dr: int = int(d[i * 4]) - r
	var dg: int = int(d[i * 4 + 1]) - g
	var db: int = int(d[i * 4 + 2]) - b
	return dr * dr + dg * dg + db * db


func _go(src: String, prefix: String) -> void:
	var img := Image.load_from_file(src)
	if img == null:
		push_error("nao abri " + src)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var n := w * h
	# cor do fundo = media dos 4 cantos
	var sr := 0
	var sg := 0
	var sb := 0
	var cnt := 0
	for cx in [0, w - 8]:
		for cy in [0, h - 8]:
			for y in 8:
				for x in 8:
					var i: int = (cy + y) * w + cx + x
					sr += d[i * 4]
					sg += d[i * 4 + 1]
					sb += d[i * 4 + 2]
					cnt += 1
	var br := sr / cnt
	var bgc := sg / cnt
	var bb := sb / cnt
	print("cor do fundo: ", br, ",", bgc, ",", bb)
	var bg := PackedByteArray()
	bg.resize(n)
	var stack := PackedInt32Array()
	var tol := 40 * 40
	# flood fill a partir de todos os pixels de fundo das bordas
	for x in w:
		for y in [0, h - 1]:
			var i: int = y * w + x
			if bg[i] == 0 and _dist2(d, i, br, bgc, bb) < tol:
				bg[i] = 1
				stack.append(i)
	for y in h:
		for x in [0, w - 1]:
			var i: int = y * w + x
			if bg[i] == 0 and _dist2(d, i, br, bgc, bb) < tol:
				bg[i] = 1
				stack.append(i)
	while stack.size() > 0:
		var i: int = stack[stack.size() - 1]
		stack.resize(stack.size() - 1)
		var x := i % w
		var y := i / w
		for nb in [[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]]:
			var nx: int = nb[0]
			var ny: int = nb[1]
			if nx < 0 or ny < 0 or nx >= w or ny >= h:
				continue
			var j: int = ny * w + nx
			if bg[j] == 0 and _dist2(d, j, br, bgc, bb) < tol:
				bg[j] = 1
				stack.append(j)
	# remove o halo claro na borda (2 passadas) e marca a borda restante como semitransparente
	for pass_i in 2:
		var kill := PackedInt32Array()
		for y in range(1, h - 1):
			for x in range(1, w - 1):
				var i := y * w + x
				if bg[i] == 1:
					continue
				if bg[i - 1] == 1 or bg[i + 1] == 1 or bg[i - w] == 1 or bg[i + w] == 1:
					if _dist2(d, i, br, bgc, bb) < 95 * 95:
						kill.append(i)
		for i in kill:
			bg[i] = 1
	var alpha := PackedByteArray()
	alpha.resize(n)
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			if bg[i] == 1:
				continue
			var edge := bg[i - 1] == 1 or bg[i + 1] == 1 or bg[i - w] == 1 or bg[i + w] == 1
			alpha[i] = 190 if edge else 255
	var cw := w / COLS
	var ch := h / ROWS
	# caixa de cada quadro (dentro da sua celula)
	var boxes: Array = []
	for r in ROWS:
		for c in COLS:
			var x0 := w
			var y0 := h
			var x1 := 0
			var y1 := 0
			for y in range(r * ch, (r + 1) * ch):
				for x in range(c * cw, (c + 1) * cw):
					if alpha[y * w + x] > 0:
						x0 = mini(x0, x)
						y0 = mini(y0, y)
						x1 = maxi(x1, x)
						y1 = maxi(y1, y)
			boxes.append([x0, y0, x1, y1])
	# linhas repetidas? compara a linha de baixo com a de cima
	var rows_used := ROWS
	var diff := 0
	var total := 0
	for c in COLS:
		for y in ch:
			for x in cw:
				var i1 := y * w + c * cw + x
				var i2 := (y + ch) * w + c * cw + x
				if alpha[i1] != alpha[i2]:
					diff += 1
				total += 1
	print("pixels diferentes entre as linhas: ", diff, " de ", total)
	if diff < total / 200:
		rows_used = 1
	# linha do chao = o ponto mais baixo entre todos os quadros; altura media do personagem
	var ground := 0
	var sum_h := 0.0
	var nfr := rows_used * COLS
	for k in nfr:
		var b: Array = boxes[k]
		ground = maxi(ground, int(b[3]) - (k / COLS) * ch)
		sum_h += float(int(b[3]) - int(b[1]) + 1)
	var avg_h := sum_h / float(nfr)
	var f := RUN_H / avg_h
	print("quadros: ", nfr, "  altura media: ", avg_h, "  fator: ", f)
	var pad := 4
	for k in nfr:
		var r := k / COLS
		var c := k % COLS
		var x0 := c * cw
		var top := r * ch
		var fw := cw
		var fh := ground + pad + 1
		var out := PackedByteArray()
		out.resize(fw * fh * 4)
		var filled := PackedByteArray()
		filled.resize(fw * fh)
		for y in fh:
			var sy := top + y
			if sy >= h:
				continue
			for x in fw:
				var i := sy * w + x0 + x
				if alpha[i] > 0:
					var o := (y * fw + x) * 4
					out[o] = d[i * 4]
					out[o + 1] = d[i * 4 + 1]
					out[o + 2] = d[i * 4 + 2]
					out[o + 3] = alpha[i]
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
		var im := Image.create_from_data(fw, fh, false, Image.FORMAT_RGBA8, out)
		im.resize(int(round(float(fw) * f)), int(round(float(fh) * f)), Image.INTERPOLATE_LANCZOS)
		var path := "%s%d.png" % [prefix, k]
		im.save_png(path)
		print("salvo ", path, " ", im.get_width(), "x", im.get_height())
