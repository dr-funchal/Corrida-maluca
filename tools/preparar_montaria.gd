extends SceneTree
## Ferramenta (so para o desenvolvimento): prepara os quadros de corrida de um heroi montado.
## Entrada: pasta com 0.png..7.png (512x512, fundo transparente). Saida: PREFIXO_m0..m7.png
## Uso: godot --headless --path . --script tools/preparar_montaria.gd -- PASTA PREFIXO
## Todos os quadros usam a mesma escala e a mesma linha do chao (a pata mais baixa).

const N := 8
const TARGET_H := 250.0   # altura media final (heroi + montaria) em pixels baked
const PAD := 4


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 2:
		push_error("argumentos: PASTA PREFIXO")
		quit(1)
		return
	_go(a[0], a[1])
	quit(0)


func _go(dir: String, prefix: String) -> void:
	var imgs: Array = []
	var boxes: Array = []
	var ground := 0
	var sum_h := 0.0
	for k in N:
		var im := Image.load_from_file("%s/%d.png" % [dir, k])
		im.convert(Image.FORMAT_RGBA8)
		imgs.append(im)
		var d := im.get_data()
		var w := im.get_width()
		var h := im.get_height()
		var x0 := w
		var y0 := h
		var x1 := 0
		var y1 := 0
		for y in h:
			for x in w:
				if d[(y * w + x) * 4 + 3] >= 24:
					x0 = mini(x0, x)
					y0 = mini(y0, y)
					x1 = maxi(x1, x)
					y1 = maxi(y1, y)
		boxes.append([x0, y0, x1, y1])
		ground = maxi(ground, y1)
		sum_h += float(y1 - y0 + 1)
	var f := TARGET_H / (sum_h / float(N))
	print(prefix, " fator ", f, " chao ", ground)
	for k in N:
		var im: Image = imgs[k]
		var w := im.get_width()
		var fh := ground + PAD + 1
		var out := _crop(im.get_data(), w, im.get_height(), 0, 0, w, fh)
		out.resize(int(round(float(w) * f)), int(round(float(fh) * f)), Image.INTERPOLATE_LANCZOS)
		var path := "res://montaria/%s_m%d.png" % [prefix, k]
		out.save_png(path)
	print("ok ", prefix)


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
