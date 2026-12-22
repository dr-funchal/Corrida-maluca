extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta uma folha com 6 poses
## (3 colunas x 2 linhas, fundo transparente) em PNGs com fundo transparente e gera
## o rosto redondo da crianca.
## Uso: godot --headless --path . --script tools/preparar_personagens.gd -- FOLHA PREFIXO ROSTO.png COR_FUNDO_ROSTO
## Ordem das poses: parada, corrida de lado, corrida de frente, agachar, pular, deslizar.

const POSES := ["stand", "run1", "run2", "duck", "jump", "slide"]
const STAND_H := 240.0


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 4:
		push_error("argumentos: FOLHA PREFIXO ROSTO COR")
		quit(1)
		return
	_process_sheet(a[0], a[1], a[2], Color.html(a[3]))
	quit(0)


func _white(d: PackedByteArray, i: int) -> bool:
	var r := d[i * 4]
	var g := d[i * 4 + 1]
	var b := d[i * 4 + 2]
	return minf(minf(r, g), b) >= 232.0 and maxf(maxf(r, g), b) - minf(minf(r, g), b) <= 26.0


func _minc(d: PackedByteArray, i: int) -> int:
	return mini(mini(d[i * 4], d[i * 4 + 1]), d[i * 4 + 2])


func _process_sheet(src: String, prefix: String, face_path: String, face_bg: Color) -> void:
	var img := Image.load_from_file(src)
	if img == null:
		push_error("nao consegui abrir " + src)
		return
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var n := w * h
	var bg := PackedByteArray()
	bg.resize(n)
	var stack := PackedInt32Array()
	# as folhas ja vem com fundo transparente: fundo = alfa baixo
	for i in n:
		if d[i * 4 + 3] < 24:
			bg[i] = 1
	# componentes conectados (8 vizinhos)
	var comp := PackedInt32Array()
	comp.resize(n)
	var infos: Array = []  # [area, minx, miny, maxx, maxy, sumx, sumy]
	var cid := 0
	for start in n:
		if bg[start] == 1 or comp[start] != 0:
			continue
		cid += 1
		var info := [0, w, h, 0, 0, 0, 0]
		comp[start] = cid
		stack.append(start)
		while stack.size() > 0:
			var i: int = stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var x := i % w
			var y := i / w
			info[0] += 1
			info[1] = mini(info[1], x)
			info[2] = mini(info[2], y)
			info[3] = maxi(info[3], x)
			info[4] = maxi(info[4], y)
			info[5] += x
			info[6] += y
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var nx: int = x + dx
					var ny: int = y + dy
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var j: int = ny * w + nx
					if bg[j] == 0 and comp[j] == 0:
						comp[j] = cid
						stack.append(j)
		infos.append(info)
	# agrupa por celula (3 colunas x 2 linhas)
	var cell_of := PackedInt32Array()
	cell_of.resize(cid + 1)
	for k in cid + 1:
		cell_of[k] = -1
	var cx_edges := [float(w) * 0.315, float(w) * 0.68]
	for k in infos.size():
		var inf: Array = infos[k]
		if inf[0] < 400:
			continue
		var mx := float(inf[5]) / float(inf[0])
		var my := float(inf[6]) / float(inf[0])
		var col := 0 if mx < cx_edges[0] else (1 if mx < cx_edges[1] else 2)
		var row := 0 if my < float(h) * 0.5 else 1
		cell_of[k + 1] = row * 3 + col
	var boxes: Array = []
	for c in 6:
		boxes.append([w, h, 0, 0])
	for k in infos.size():
		var cell := cell_of[k + 1]
		if cell < 0:
			continue
		var inf: Array = infos[k]
		var b: Array = boxes[cell]
		b[0] = mini(b[0], inf[1])
		b[1] = mini(b[1], inf[2])
		b[2] = maxi(b[2], inf[3])
		b[3] = maxi(b[3], inf[4])
	var sb: Array = boxes[0]
	var stand_h: float = float(int(sb[3]) - int(sb[1]) + 1)
	var f := STAND_H / stand_h
	print("altura da pose parada: ", stand_h, "  fator: ", f)
	var pad := 8
	for c in 6:
		var b: Array = boxes[c]
		var x0: int = b[0]
		var y0: int = b[1]
		var x1: int = b[2]
		var y1: int = b[3]
		var pw: int = x1 - x0 + 1 + pad * 2
		var ph: int = y1 - y0 + 1 + pad * 2
		var out := PackedByteArray()
		out.resize(pw * ph * 4)
		var filled := PackedByteArray()
		filled.resize(pw * ph)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var i: int = y * w + x
				if bg[i] == 0 and cell_of[comp[i]] == c:
					var px: int = x - x0 + pad
					var py: int = y - y0 + pad
					var o: int = (py * pw + px) * 4
					out[o] = d[i * 4]
					out[o + 1] = d[i * 4 + 1]
					out[o + 2] = d[i * 4 + 2]
					out[o + 3] = d[i * 4 + 3]
					filled[py * pw + px] = 1
		# espalha a cor para os pixels transparentes vizinhos (evita borda branca ao reduzir)
		for pass_i in 6:
			var add := PackedInt32Array()
			for y in range(1, ph - 1):
				for x in range(1, pw - 1):
					var i := y * pw + x
					if filled[i] == 0 and (filled[i - 1] == 1 or filled[i + 1] == 1 or filled[i - pw] == 1 or filled[i + pw] == 1):
						add.append(i)
			for i in add:
				var src_i := i - 1
				if filled[i - 1] != 1:
					src_i = i + 1
					if filled[i + 1] != 1:
						src_i = i - pw
						if filled[i - pw] != 1:
							src_i = i + pw
				out[i * 4] = out[src_i * 4]
				out[i * 4 + 1] = out[src_i * 4 + 1]
				out[i * 4 + 2] = out[src_i * 4 + 2]
			for i in add:
				filled[i] = 2
			for i in add:
				filled[i] = 1
		var pose := Image.create_from_data(pw, ph, false, Image.FORMAT_RGBA8, out)
		# rosto: a partir da pose parada, antes de reduzir
		if c == 0:
			var s := int(float(ph - pad * 2) * 0.34)
			var hx := pw / 2 - s / 2
			var face := Image.create(s, s, false, Image.FORMAT_RGBA8)
			face.fill(face_bg)
			face.blend_rect(pose, Rect2i(hx, pad, s, s), Vector2i(0, 0))
			face.resize(256, 256, Image.INTERPOLATE_LANCZOS)
			face.save_png(face_path)
		pose.resize(int(round(float(pw) * f)), int(round(float(ph) * f)), Image.INTERPOLATE_LANCZOS)
		var path := "%s_%s.png" % [prefix, POSES[c]]
		pose.save_png(path)
		print("salvo ", path, "  ", pose.get_width(), "x", pose.get_height())
