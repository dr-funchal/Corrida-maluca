extends SceneTree
## Ferramenta (so para o desenvolvimento): recorta de arte-nova/todas_poses.png as poses de frente
## que a tela de escolha usa (personagens/<prefixo>_frente.png e _frente_pulo.png) e, de arte-nova/retratos.png, o rosto redondo.
## Uso: godot --headless --path . --script tools/recortar_menu.gd

const SHEET := "res://arte-nova/todas_poses.png"
const COL_W := 161
const PORTRAITS := "res://arte-nova/retratos.png"
const FACE_SIDE := 600
## prefixo: [topo da linha na folha, numero da foto, cor do fundo do rosto, centro do rosto em retratos.png]
const WHO := {"t": [1932, 3, "ffddcf", 458], "b": [1290, 4, "d8f0dc", 1327]}
const POSES := {"frente": [0, "stand"], "frente_pulo": [2, "jump"]}


func _init() -> void:
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(SHEET))
	sheet.convert(Image.FORMAT_RGBA8)
	for pre in WHO:
		for nm in POSES:
			var col: int = POSES[nm][0]
			var im := _figure(sheet.get_region(Rect2i(col * COL_W, WHO[pre][0] - 10, COL_W, 170)))
			# mesma altura da pose que o jogo ja usava, para o tamanho na tela nao mudar
			var old := Image.load_from_file(ProjectSettings.globalize_path("res://personagens/%s_%s.png" % [pre, POSES[nm][1]]))
			var k := float(old.get_height()) / float(im.get_height())
			im.resize(int(round(im.get_width() * k)), old.get_height(), Image.INTERPOLATE_LANCZOS)
			im.save_png("res://personagens/%s_%s.png" % [pre, nm])
			print(pre, "_", nm, " ", im.get_size())
	_faces()
	quit()


## Fica com a figura e as partes soltas dela (punho erguido), descarta sobras das vizinhas nas bordas.
func _figure(cell: Image) -> Image:
	var w := cell.get_width()
	var h := cell.get_height()
	var lab := PackedInt32Array()
	lab.resize(w * h)
	var best := 0
	var best_n := 0
	var id := 0
	var keep := {}
	for s in w * h:
		if lab[s] != 0 or cell.get_pixel(s % w, s / w).a < 0.1:
			continue
		id += 1
		var n := 0
		var edge := false
		var stack: Array = [s]
		lab[s] = id
		while not stack.is_empty():
			var p: int = stack.pop_back()
			n += 1
			if p % w == 0 or p % w == w - 1 or p / w == 0 or p / w == h - 1:
				edge = true
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var x: int = p % w + dx
					var y: int = p / w + dy
					if x >= 0 and x < w and y >= 0 and y < h and lab[y * w + x] == 0 and cell.get_pixel(x, y).a >= 0.1:
						lab[y * w + x] = id
						stack.append(y * w + x)
		if n > best_n:
			best_n = n
			best = id
		if n >= 25 and not edge:
			keep[id] = true
	for s in w * h:
		if lab[s] != best and not keep.has(lab[s]):
			cell.set_pixel(s % w, s / w, Color(0, 0, 0, 0))
	return cell.get_region(cell.get_used_rect())


## Fotos redondas: recorta os dois retratos de arte-nova/retratos.png (um em cada metade).
func _faces() -> void:
	var img := Image.load_from_file(ProjectSettings.globalize_path(PORTRAITS))
	img.convert(Image.FORMAT_RGBA8)
	# franja colorida do recorte: o que e quase transparente some
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a < 0.5:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	for pre in WHO:
		var side: int = FACE_SIDE
		var face := Image.create(side, side, false, Image.FORMAT_RGBA8)
		face.fill(Color(WHO[pre][2]))
		face.blend_rect(img, Rect2i(int(WHO[pre][3]) - side / 2, 15, side, side), Vector2i.ZERO)
		face.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		face.save_png("res://fotos/%d.png" % WHO[pre][1])
