extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta uma folha 4 colunas x 3 linhas com fundo transparente:
##   linha 1 = 4 quadros de corrida; linha 2 = repeticao (ignorada);
##   linha 3 = agachar, pulo subindo, pulo encolhido, aterrissagem.
## Gera PREFIXO_r0..r3.png, PREFIXO_stand/duck/jump/slide.png e o rosto redondo.
## Uso: godot --headless --path . --script tools/preparar_adulto.gd -- FOLHA PREFIXO ROSTO.png COR
## A pose "stand" aproveita o quadro compacto da corrida (coluna 2, linha 1).

const COLS := 4
const ROWS := 3
const RUN_H := 232.0
const PAD := 6


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 4:
		push_error("argumentos: FOLHA PREFIXO ROSTO COR")
		quit(1)
		return
	_go(a[0], a[1], a[2], Color.html(a[3]))
	quit(0)


func _go(src: String, prefix: String, face_path: String, face_bg: Color) -> void:
	var img := Image.load_from_file(src)
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var d := img.get_data()
	var cw := w / COLS
	var ch := h / ROWS
	# caixa de cada celula
	var boxes: Array = []
	for r in ROWS:
		for c in COLS:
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
	var ground := 0
	var sum_h := 0.0
	for k in 4:
		var b: Array = boxes[k]
		ground = maxi(ground, int(b[3]))
		sum_h += float(int(b[3]) - int(b[1]) + 1)
	var f := RUN_H / (sum_h / 4.0)
	print("fator de escala: ", f)
	# quadros de corrida: celula inteira na horizontal, ate a linha do chao
	for k in 4:
		var x0 := k * cw
		var fh := ground + PAD + 1
		var im := _crop(d, w, h, x0, 0, cw, fh)
		_save(im, f, "%s_r%d.png" % [prefix, k])
	# poses estaticas: caixa justa
	var names := {"stand": 1, "duck": 8, "jump": 10, "slide": 11}
	for nm in names:
		var b: Array = boxes[names[nm]]
		var bx: int = b[0] - PAD
		var by: int = b[1] - PAD
		var bw: int = b[2] - b[0] + 1 + PAD * 2
		var bh: int = b[3] - b[1] + 1 + PAD * 2
		var im := _crop(d, w, h, bx, by, bw, bh)
		_save(im, f, "%s_%s.png" % [prefix, nm])
		if nm == "stand":
			_face(im, b, face_path, face_bg)


## Recorta uma regiao e espalha a cor das bordas para os pixels transparentes (evita halo ao reduzir).
func _crop(d: PackedByteArray, w: int, h: int, x0: int, y0: int, fw: int, fh: int) -> Image:
	var out := PackedByteArray()
	out.resize(fw * fh * 4)
	var filled := PackedByteArray()
	filled.resize(fw * fh)
	for y in fh:
		var sy := y0 + y
		if sy < 0 or sy >= h:
			continue
		for x in fw:
			var sx := x0 + x
			if sx < 0 or sx >= w:
				continue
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


func _save(im: Image, f: float, path: String) -> void:
	im.resize(int(round(float(im.get_width()) * f)), int(round(float(im.get_height()) * f)), Image.INTERPOLATE_LANCZOS)
	im.save_png(path)
	print("salvo ", path, " ", im.get_width(), "x", im.get_height())


## Rosto: quadrado no topo da pose, centrado na media horizontal do topo (cabeca).
func _face(pose: Image, b: Array, face_path: String, face_bg: Color) -> void:
	var pw := pose.get_width()
	var ph := pose.get_height()
	var sx := 0.0
	var cnt := 0
	for y in range(PAD, PAD + int(float(ph) * 0.12)):
		for x in pw:
			if pose.get_pixel(x, y).a > 0.5:
				sx += float(x)
				cnt += 1
	var hx := int(sx / float(maxi(cnt, 1)))
	var s := int(float(ph - PAD * 2) * 0.34)
	var face := Image.create(s, s, false, Image.FORMAT_RGBA8)
	face.fill(face_bg)
	face.blend_rect(pose, Rect2i(hx - s / 2, PAD - 2, s, s), Vector2i(0, 0))
	face.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	face.save_png(face_path)
