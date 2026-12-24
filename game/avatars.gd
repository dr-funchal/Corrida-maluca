extends RefCounted
## Fotos redondas e poses de cada jogador (com cache). Serve para qualquer numero de jogadores:
## basta cadastrar em data/players.gd e colocar fotos/N.png e personagens/<prefixo>_*.png.

const Players = preload("res://data/players.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Costumes = preload("res://data/costumes.gd")
const Fits = preload("res://data/encaixes.gd")
const MOUNT_N := 8   # quadros de corrida montado (montaria/<prefixo>_m0..m7.png)

const POSES := ["stand", "duck", "jump", "slide"]
const RUN_N := 4  # quadros do ciclo de corrida (<prefixo>_r0.png ...)
## golpes na luta contra o chefao (<prefixo>_cima.png ...); sem a imagem, usa a pose parecida
const MOVES := {"cima": "jump", "baixo": "slide", "poder": "jump"}
## movimentos novos; nestas poses as fantasias ficam guardadas
const TRICKS := ["bola", "estica", "planar", "pisao", "arranca"]
const PHOTO_DIR := "res://fotos/"
const SHADER_CODE := """shader_type canvas_item;
uniform float radius = 80.0;
varying vec2 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	float dd = distance(lp, vec2(radius));
	COLOR = texture(TEXTURE, UV);
	COLOR.a *= 1.0 - smoothstep(radius - 1.5, radius, dd);
}
"""

static var expedition := false   # no Templo: chapeu de explorador e chicote na cintura
static var _photos: Array = []
static var _poses: Array = []
static var _shader: Shader
static var _anchors: Dictionary = {}


static func _ensure() -> void:
	if not _photos.is_empty():
		return
	_shader = Shader.new()
	_shader.code = SHADER_CODE
	for i in Players.count():
		_photos.append(_load_photo(i))
		_poses.append(_load_poses(i))


static func _load_photo(i: int) -> Texture2D:
	for ext in ["png", "jpg", "jpeg", "webp"]:
		var path := "%s%d.%s" % [PHOTO_DIR, i + 1, ext]
		if ResourceLoader.exists(path):
			return load(path)
	return null


static func _load_poses(i: int) -> Dictionary:
	var d := {}
	var pre: String = Players.LIST[i]["prefix"]
	for p in POSES:
		d[p] = load("res://personagens/%s_%s.png" % [pre, p])
	for r in RUN_N:
		d["run%d" % r] = load("res://personagens/%s_r%d.png" % [pre, r])
	for mv in MOVES:
		var vp := "res://personagens/%s_%s.png" % [pre, mv]
		if ResourceLoader.exists(vp):
			d[mv] = load(vp)
	for m in MOUNT_N:
		var mp := "res://montaria/%s_m%d.png" % [pre, m]
		if ResourceLoader.exists(mp):
			d["m%d" % m] = load(mp)
	for tr in TRICKS:
		var tp := "res://personagens/%s_%s.png" % [pre, tr]
		if ResourceLoader.exists(tp):
			d[tr] = load(tp)
	var fp := "res://personagens/%s_foguete.png" % pre
	if Fits.RIDE.has(pre) and ResourceLoader.exists(fp):
		d["foguete"] = load(fp)
	# parado de frente, so na tela de escolha (para quem corre de perfil)
	for fr in ["frente", "frente_pulo"]:
		var frp := "res://personagens/%s_%s.png" % [pre, fr]
		if ResourceLoader.exists(frp):
			d[fr] = load(frp)
	# deitado na montaria, para passar por baixo dos obstaculos
	var dp := "res://montaria/%s_mduck.png" % pre
	if ResourceLoader.exists(dp):
		d["mduck"] = load(dp)
	return d


static func move_pose(i: int, move: String) -> String:
	_ensure()
	return move if _poses[i].has(move) else MOVES.get(move, move)


## Pose da tela de escolha: de frente para a camera, quando o jogador tem a imagem.
static func menu_pose(i: int, pose: String) -> String:
	_ensure()
	var front := "frente_pulo" if pose == "jump" else "frente"
	return front if _poses[i].has(front) else pose


static func has_pose(i: int, pose: String) -> bool:
	_ensure()
	return _poses[i].has(pose)


## Tem a pose sentada para o foguete?
static func can_ride(i: int) -> bool:
	_ensure()
	return _poses[i].has("foguete")


## Maos de quem vai no foguete, relativas ao assento.
static func ride_hands(i: int) -> Vector2:
	var r: Array = Fits.RIDE[Players.LIST[i]["prefix"]]
	return r[1] - r[0]


## Canto da imagem em relacao a origem do heroi: o meio dos pes ou, no foguete, o assento.
static func _corner(i: int, key: String) -> Vector2:
	if key == "foguete":
		return -(Fits.RIDE[Players.LIST[i]["prefix"]][0] as Vector2)
	var tex: Texture2D = _poses[i][key]
	return Vector2(-tex.get_width() / 2.0, -tex.get_height() + 4.0)


static func has_mount(i: int) -> bool:
	_ensure()
	return _poses[i].has("m0")


static func has_photo(i: int) -> bool:
	_ensure()
	return _photos[i] != null


## Foto redonda com moldura colorida. Devolve null se o jogador nao tem foto.
static func photo(i: int, d: float) -> Control:
	_ensure()
	if _photos[i] == null:
		return null
	var ring := maxf(4.0, d * 0.045)
	var root := Control.new()
	root.size = Vector2(d, d)
	root.pivot_offset = Vector2(d, d) / 2.0
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(UiKit.panel(Vector2.ZERO, Vector2(d, d), Color(1, 1, 1), Players.color_of(i), int(ring), int(d / 2.0)))
	var tr := TextureRect.new()
	tr.texture = _photos[i]
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.position = Vector2(ring, ring)
	tr.size = Vector2(d - ring * 2.0, d - ring * 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("radius", (d - ring * 2.0) / 2.0)
	tr.material = mat
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr)
	return root


## Poses montadas: mstand/mjump/mduck/mhit reaproveitam os quadros m1/m6/m4/m3 (so ha ciclo de corrida).
const MOUNT_ALIAS := {"mstand": "m1", "mjump": "m6", "mduck": "m4", "mhit": "m3"}


static func set_pose(h: Dictionary, pose: String, i: int) -> void:
	if h["pose"] == pose:
		return
	h["pose"] = pose
	var key: String = pose if _poses[i].has(pose) else MOUNT_ALIAS.get(pose, pose)
	var tex: Texture2D = _poses[i][key]
	var spr: Sprite2D = h["spr"]
	spr.texture = tex
	spr.offset = _corner(i, key)
	var m := 0.85 if (pose == "duck" or (pose == "mduck" and key != "mduck")) else 1.0
	spr.scale = Vector2(m, m)
	_place_costumes(h, key, i, m)


## Ponto de encaixe (topo da cabeca) de uma pose, relativo a origem do heroi (centro dos pes).
static func head_anchor(i: int, key: String) -> Vector2:
	var ck := "%d_%s" % [i, key]
	if _anchors.has(ck):
		return _anchors[ck]
	var tex: Texture2D = _poses[i][key]
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var row := w
	var hh := img.get_height()
	var d := img.get_data()
	var x0 := 0
	if key == "mduck":
		x0 = int(float(w) * 0.64)  # deitado: pula o cabelo voando e procura so a cabeca
	if key == "jump" or key == "cima":
		w = int(float(w) * 0.66)   # no pulo o ponto mais alto e o punho (a direita): procura so a cabeca
	var top := 0
	for y in hh:
		var found := false
		for x in range(x0, w):
			if d[(y * row + x) * 4 + 3] > 128:
				found = true
				break
		if found:
			top = y
			break
	var sx := 0.0
	var cnt := 0
	for y in range(top, mini(top + 10, hh)):
		for x in range(x0, w):
			if d[(y * row + x) * 4 + 3] > 128:
				sx += float(x)
				cnt += 1
	var hx := sx / float(maxi(cnt, 1))
	var a := Vector2(hx - float(row) / 2.0, float(top) - float(hh) + 4.0)
	_anchors[ck] = a
	return a


## Cria os nos das fantasias equipadas (cabeca, rosto, costas) do jogador 'i' no heroi 'h'.
## try_on: fantasia so para experimentar no espelho do guarda-roupa (mesmo sem ter comprado).
static func apply_costumes(h: Dictionary, i: int, try_on: String = "") -> void:
	if h.has("costumes"):
		for k in h["costumes"]:
			h["costumes"][k].queue_free()
	h["costumes"] = {}
	var root: Node2D = h["root"]
	for slot in ["back", "head", "face"]:
		var id: String = Save.equipped(i, slot)
		if try_on != "" and Costumes.item(try_on)["slot"] == slot:
			id = try_on
		elif id == "" or not Save.owns(i, id):
			continue
		if expedition and slot == "head":
			continue
		h["costumes"][slot] = _costume(root, id)
	if expedition:
		h["costumes"]["head"] = _costume(root, "explorador")
		h["costumes"]["hip"] = _costume(root, "chicote")
	var cur: String = h["pose"]
	h["pose"] = ""
	set_pose(h, cur if cur != "" else "stand", i)


static func _costume(root: Node2D, id: String) -> Node2D:
	var n := Node2D.new()   # a origem do no e o ponto que encosta no heroi
	n.add_child(Sprite2D.new())
	n.set_meta("id", id)
	root.add_child(n)
	return n


## Medidas da pose 'key' do jogador 'i', relativas a origem do heroi (centro dos pes).
static func rig(i: int, key: String) -> Dictionary:
	var ck := "rig%d_%s" % [i, key]
	if _anchors.has(ck):
		return _anchors[ck]
	var pre: String = Players.LIST[i]["prefix"]
	var o := _corner(i, key)
	var r := {}
	var mounted := key.begins_with("m")
	if Fits.FIT.has(pre) and Fits.FIT[pre].has(key):
		var f: Array = Fits.FIT[pre][key]
		r = {"view": f[0], "head": f[1] + o, "eyes": f[2] + o, "back": f[3] + o, "w": f[4], "tilt": f[5], "lean": f[6], "u": Fits.BODY}
	else:
		var a := head_anchor(i, key)
		var m: Array = Fits.MOUNT.get(pre, [1, Vector2(18, 36), Vector2(-28, 64), 54.0]) if mounted else [2, Vector2(18, 34), Vector2(-24, 66), 54.0]
		if key == "stand" and Players.LIST[i].get("front", false):
			m = [0, Vector2(0, 42), Vector2(0, 76), 54.0]
		r = {"view": m[0], "head": a, "eyes": a + m[1], "back": a + m[2], "w": m[3], "tilt": 0.0, "lean": 0.15 if mounted else 0.05, "u": Fits.BODY_MOUNT if mounted else Fits.BODY}
	_anchors[ck] = r
	return r


static func _place_costumes(h: Dictionary, key: String, i: int, m: float) -> void:
	if not h.has("costumes") or h["costumes"].is_empty():
		return
	var trick := key in TRICKS
	for n in h["costumes"].values():
		n.visible = not trick
	if trick:
		return
	var r := rig(i, key)
	var view: int = r["view"]
	for slot in h["costumes"]:
		var n: Node2D = h["costumes"][slot]
		var id: String = n.get_meta("id")
		# oculos e bigode so mudam de figura no perfil; o que vai nas costas, sempre que nao esta de frente
		var side: bool = Costumes.SIDE.has(id) and (view == 2 or (view == 1 and slot == "back"))
		var wear: Array = Costumes.SIDE[id] if side else Costumes.WEAR[id]
		var spr: Sprite2D = n.get_child(0)
		spr.texture = load("res://cenarios/v_%s.png" % id if side else "res://icones/%s.png" % id)
		var unit: float = r["u"] if slot == "back" or slot == "hip" else r["w"]
		var k: float = unit * float(wear[2]) / float(wear[1])
		spr.scale = Vector2(k * (0.86 if slot == "face" and view == 1 and id != "clownnose" else 1.0), k)
		spr.position = (spr.texture.get_size() * 0.5 - (wear[0] as Vector2)) * spr.scale
		var off: Vector2 = wear[3]
		if id == "clownnose" and view > 0:
			off = Costumes.NOSE_SIDE if view == 2 else Costumes.NOSE_TURN
		var turn: float = r["lean"] if slot == "back" or slot == "hip" else r["tilt"]
		var flat: bool = turn > 0.9   # deitado no bicho
		if id == "cape":
			turn *= 0.55 if flat else 0.35
			if flat:
				off.y -= 0.12
				spr.scale *= 0.8
				spr.position *= 0.8
		elif id in Costumes.WINGS and turn > 0.4:   # abaixado: as asas encolhem e dobram para tras
			turn = -0.4 if flat else -0.6
			off.y -= 0.42 if flat else 0.25
			spr.scale *= 0.72 if flat else 0.82
			spr.position *= 0.72 if flat else 0.82
		if slot == "hip":
			off = Vector2(0.20, 0.98 if key != "duck" else 0.55)
		n.position = ((r[{"head": "head", "face": "eyes", "back": "back", "hip": "back"}[slot]] as Vector2) + (off * unit).rotated(turn)) * m
		n.scale = Vector2(m, m)
		n.rotation = turn
		n.set_meta("turn", turn)
		if slot == "back":
			var body: Node = h["spr"]
			if (side and id in Costumes.PACKS) != (n.get_index() > body.get_index()):
				n.get_parent().move_child(n, body.get_index())


## Capa e asas balancam; o resto fica firme nas costas.
static func tick_costumes(h: Dictionary, t: float) -> void:
	if h.has("costumes") and h["costumes"].has("back"):
		var n: Node2D = h["costumes"]["back"]
		var amp: float = {"cape": 0.07, "angel": 0.16, "butterfly": 0.18}.get(n.get_meta("id"), 0.02)
		n.rotation = float(n.get_meta("turn", 0.0)) + sin(t * 9.0) * amp


static func build_hero(i: int, parent: Node, with_costumes: bool = false) -> Dictionary:
	_ensure()
	var root := Node2D.new()
	parent.add_child(root)
	var spr := Sprite2D.new()
	spr.centered = false
	root.add_child(spr)
	var h := {"root": root, "spr": spr, "pose": ""}
	set_pose(h, "stand", i)
	if with_costumes:
		apply_costumes(h, i)
	return h
