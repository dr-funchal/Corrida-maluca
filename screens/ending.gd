extends Node2D
## Final do jogo, como nos videogames: 1) festa no castelo com podio, trofeu e fogos;
## 2) creditos subindo enquanto a familia corre pelos mundos com os chefoes (agora amigos); 3) "FIM".
## Qualquer botao pula para a cena seguinte; no "FIM" volta ao menu.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const Bosses = preload("res://data/bosses.gd")
const Worlds = preload("res://data/worlds.gd")

enum Scene { PARTY, CREDITS, THE_END }

const W := 1280.0
const CONFETTI := 50
const BURSTS := 6
const PARTY_LEN := 15.0
const WORLD_LEN := 8.0                # tempo em cada mundo durante os creditos
const LAND := ["restaurante", "amazonia", "china", "reino", "franca"]
const LAND_BOTTOM := [580.0, 660.0, 724.0]
const LAND_SPEED := [40.0, 130.0, 330.0]
const TOP := Vector2(640, 498)        # degrau mais alto do podio
const STEPS := [Vector2(470, 545), Vector2(810, 545), Vector2(310, 578), Vector2(970, 578)]
const GOLD := Color(1, 0.86, 0.3)

var _scene := Scene.PARTY
var _dyn: Node2D
var _veil: ColorRect
var _hint: Label
var _t := 0.0
var _player := 0
var _score := 0
var _stars := 0
var _max_stars := 0
var _first := false
var _heroes: Array = []
var _conf: Array = []
var _bursts: Array = []
var _next_burst := 0.0
var _trophy: Sprite2D
var _rays: Node2D
var _title: Sprite2D
var _count: Label
var _land: Array = []
var _roll: Node2D
var _roll_h := 0.0
var _friend: Sprite2D
var _seg := -1
var _landed := false


func setup() -> void:
	_dyn = Node2D.new()
	add_child(_dyn)
	_hint = UiKit.label("Aperte qualquer botão para continuar", 24, Color.WHITE, Vector2(0, 682), Vector2(W, 34))
	add_child(_hint)
	_veil = ColorRect.new()
	_veil.color = Color(0.05, 0.02, 0.14)
	_veil.size = Vector2(W, 720)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	visible = false


func open(player: int, score: int, stars: int, max_stars: int, first: bool) -> void:
	_player = player
	_score = score
	_stars = stars
	_max_stars = max_stars
	_first = first
	visible = true
	Sound.music(Sound.ENDING_TRACK)
	_go(Scene.PARTY)


func close() -> void:
	if visible:
		Sound.back_to_world_music()
	visible = false
	_clear()


func _clear() -> void:
	for ch in _dyn.get_children():
		ch.queue_free()
	_heroes.clear()
	_conf.clear()
	_bursts.clear()
	_land.clear()


func _go(s: Scene) -> void:
	_clear()
	_scene = s
	_t = 0.0
	_landed = false
	_next_burst = 0.6
	_hint.visible = false
	_veil.color.a = 1.0
	match s:
		Scene.PARTY: _build_party()
		Scene.CREDITS: _build_credits()
		Scene.THE_END: _build_the_end()


# ---------------------------------------------------------------- pecas

func _pic(path: String, pos: Vector2, parent: Node = null) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.position = pos
	(parent if parent != null else _dyn).add_child(s)
	return s


func _shape(painter: Callable, pos: Vector2 = Vector2.ZERO, parent: Node = null) -> Node2D:
	var s := ShapeS.new()
	s.painter = painter
	s.position = pos
	(parent if parent != null else _dyn).add_child(s)
	return s


func _night() -> void:
	_shape(func(c: CanvasItem) -> void:
		var a := Color(0.07, 0.05, 0.28)
		var b := Color(0.62, 0.28, 0.68)
		c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W, 0), Vector2(W, 560), Vector2(0, 560)]), PackedColorArray([a, a, b, b]))
		var r := RandomNumberGenerator.new()
		r.seed = 7
		for i in 90:
			c.draw_circle(Vector2(r.randf() * W, r.randf() * 400.0), r.randf_range(1.0, 2.8), Color(1, 1, 0.85, r.randf_range(0.4, 1.0))))
	for i in BURSTS:
		var col := Color.from_hsv(float(i) / float(BURSTS), 0.55, 1.0)
		var n := _shape(func(c: CanvasItem) -> void:
			for ring in 3:
				var rad := 150.0 - float(ring) * 46.0
				var cnt := 22 - ring * 6
				for k in cnt:
					var d := Vector2.from_angle(TAU * (float(k) + 0.5 * float(ring)) / float(cnt))
					c.draw_line(d * rad * 0.72, d * rad, Color(col, 0.55), 3.0)
					c.draw_circle(d * rad, 5.0 - float(ring), Color.WHITE if ring == 1 else col.lightened(0.3)))
		n.visible = false
		_bursts.append({"n": n, "t": 9.0, "s": 1.0})


func _castle(tint: Color) -> void:
	_night()
	var s := _pic("res://mapa/final_festa.png", Vector2.ZERO)
	s.centered = false
	s.modulate = tint


func _confetti() -> void:
	for i in CONFETTI:
		var r := ColorRect.new()
		r.size = Vector2(10, 16)
		r.color = Color.from_hsv(randf(), 0.7, 1.0)
		r.position = Vector2(randf() * W, randf() * -720.0)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dyn.add_child(r)
		_conf.append([r, randf_range(120.0, 260.0), randf() * TAU])


func _hero(i: int, k: float) -> Dictionary:
	var h := Avatars.build_hero(i, _dyn, true)
	h["root"].scale = Vector2.ONE * Players.hero_scale(i) * k
	h["i"] = i
	_heroes.append(h)
	return h


## Ordem na tela: quem venceu primeiro, depois os outros.
func _order() -> Array:
	var o: Array = [_player]
	for i in Players.count():
		if i != _player:
			o.append(i)
	return o


# ---------------------------------------------------------------- cenas

func _build_party() -> void:
	_castle(Color(0.88, 0.84, 1.0))
	_rays = _shape(func(c: CanvasItem) -> void:
		for i in 12:
			var a := TAU * float(i) / 12.0
			c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(a) * 330.0, Vector2.from_angle(a + 0.26) * 330.0]),
				PackedColorArray([Color(1, 0.95, 0.6, 0.55), Color(1, 0.9, 0.5, 0.0), Color(1, 0.9, 0.5, 0.0)])))
	var o := _order()
	for k in range(mini(o.size(), STEPS.size() + 1) - 1, -1, -1):
		var h := _hero(o[k], 1.0)
		h["goal"] = TOP if k == 0 else STEPS[k - 1]
		h["at"] = 1.0 + float(k) * 0.5 if k > 0 else 3.2
	if o.size() <= STEPS.size():
		var dog := _shape(func(c: CanvasItem) -> void: Art.pet_dog(c), STEPS[STEPS.size() - 1] + Vector2(0, -8))
		dog.scale = Vector2(1.15, 1.15)
	_trophy = _pic("res://mapa/final_trofeu.png", Vector2(640, -200))
	_title = _pic("res://mapa/final_venceu.png", Vector2(640, 88))
	_title.scale = Vector2.ZERO
	var bar := UiKit.panel(Vector2(130, 612), Vector2(1020, 66), Color(0.14, 0.07, 0.36, 0.9), GOLD, 5, 33)
	_dyn.add_child(bar)
	_count = UiKit.label("", 34, Color.WHITE, Vector2(130, 620), Vector2(1020, 50))
	_dyn.add_child(_count)
	_confetti()
	Sound.say("win", _player, true)


func _build_credits() -> void:
	_shape(func(c: CanvasItem) -> void:
		var a := Color(0.36, 0.66, 0.98)
		var b := Color(1.0, 0.86, 0.80)
		c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W, 0), Vector2(W, 600), Vector2(0, 600)]), PackedColorArray([a, a, b, b])))
	for i in 3:
		var s := Sprite2D.new()
		s.centered = false
		s.region_enabled = true
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_dyn.add_child(s)
		_land.append(s)
	_friend = _pic("res://chefes/robo_idle0.png", Vector2(140, 440))
	_friend.flip_h = true
	_friend.scale = Vector2(0.72, 0.72)
	var o := _order()
	for k in range(o.size() - 1, -1, -1):
		var h := _hero(o[k], 0.92)
		h["x"] = 640.0 - float(k) * 108.0
	_seg = -1
	_dyn.add_child(UiKit.panel(Vector2(760, -20), Vector2(480, 760), Color(0.10, 0.05, 0.30, 0.84), Color(1, 0.86, 0.3, 0.8), 4, 0))
	_roll = Node2D.new()
	_dyn.add_child(_roll)
	_roll_h = 0.0
	_line("Corrida Maluca", 58, GOLD, 100)
	_line("Estrelando", 34, Color(0.75, 0.88, 1), 60)
	for i in o:
		var ph := Avatars.photo(i, 150.0)
		if ph != null:
			ph.position = Vector2(925, _roll_h)
			_roll.add_child(ph)
			_roll_h += 156.0
		_line(Players.name_of(i), 48, Players.color_of(i).lightened(0.4), 92)
	_roll_h += 40.0
	_line("Os chefões", 34, Color(0.75, 0.88, 1), 60)
	for i in Bosses.IDS.size():
		var b := _pic("res://chefes/%s_idle0.png" % Bosses.IDS[i], Vector2(1000, _roll_h + 100.0), _roll)
		b.scale = Vector2(0.5, 0.5)
		_roll_h += 205.0
		_line(Bosses.NAMES[i], 36, Color.WHITE, 80)
	_roll_h += 40.0
	_line("Os amigos", 34, Color(0.75, 0.88, 1), 95)
	var dog := _shape(func(c: CanvasItem) -> void: Art.pet_dog(c), Vector2(1000, _roll_h + 60.0), _roll)
	dog.scale = Vector2(1.4, 1.4)
	_roll_h += 125.0
	_line("Totó", 40, Color.WHITE, 80)
	var cat := _shape(func(c: CanvasItem) -> void: Art.mount_item(c), Vector2(1000, _roll_h + 60.0), _roll)
	cat.scale = Vector2(1.8, 1.8)
	_roll_h += 125.0
	_line("Orion", 40, Color.WHITE, 100)
	_line("Os mundos", 34, Color(0.75, 0.88, 1), 56)
	for n in Worlds.NAMES:
		_line(n, 36, Color.WHITE, 52)
	_roll_h += 70.0
	_line("Feito em família,", 38, GOLD, 50)
	_line("com muito carinho", 38, GOLD, 90)
	var hrt := _shape(func(c: CanvasItem) -> void: Art.heart(c), Vector2(1000, _roll_h + 40.0), _roll)
	hrt.scale = Vector2(2.6, 2.6)
	_roll_h += 130.0


func _line(txt: String, size: int, col: Color, step: float) -> void:
	var l := UiKit.label("", size, col, Vector2(775, _roll_h), Vector2(450, float(size) * 1.5))
	UiKit.fit(l, txt, size, 450.0)
	_roll.add_child(l)
	_roll_h += step


func _build_the_end() -> void:
	_castle(Color(0.42, 0.36, 0.66))
	_title = _pic("res://mapa/final_fim.png", Vector2(640, -200))
	_dyn.add_child(UiKit.label("Obrigado por jogar, %s!" % Players.name_of(_player), 44, Color.WHITE, Vector2(0, 372), Vector2(W, 62)))
	var o := _order()
	for k in o.size():
		var h := _hero(o[k], 1.0)
		var side := float((k + 1) / 2) * (1.0 if k % 2 == 1 else -1.0)
		h["goal"] = Vector2(640.0 + side * 170.0, 626.0)
	if _first:
		_dyn.add_child(UiKit.panel(Vector2(340, 638), Vector2(600, 44), Color(0.14, 0.07, 0.36, 0.92), GOLD, 4, 22))
		_dyn.add_child(UiKit.label("Novidade: Corrida Infinita liberada!", 27, GOLD, Vector2(340, 641), Vector2(600, 38)))
	_confetti()


# ---------------------------------------------------------------- quadro a quadro

func _tick_bursts(delta: float) -> void:
	_next_burst -= delta
	for b in _bursts:
		b["t"] += delta
		var n: Node2D = b["n"]
		var t: float = b["t"]
		if t > 1.5:
			n.visible = false
			if _next_burst <= 0.0:
				_next_burst = randf_range(0.3, 0.75)
				b["t"] = 0.0
				b["s"] = randf_range(0.7, 1.25)
				var left := randf() < 0.5
				n.position = Vector2(randf_range(80.0, 400.0) if left else randf_range(880.0, 1200.0), randf_range(150.0, 300.0))
				n.scale = Vector2.ZERO
				n.modulate.a = 1.0
				n.visible = true
			continue
		n.scale = Vector2.ONE * float(b["s"]) * (1.0 - pow(1.0 - minf(t / 0.8, 1.0), 3.0))
		n.modulate.a = clampf((1.5 - t) / 0.8, 0.0, 1.0)
		n.position.y += 22.0 * delta


func _tick_confetti(delta: float) -> void:
	for c in _conf:
		var r: ColorRect = c[0]
		r.position += Vector2(sin(_t * 2.0 + c[2]) * 50.0, c[1]) * delta
		r.rotation += 3.0 * delta
		if r.position.y > 730.0:
			r.position = Vector2(randf() * W, -20.0)


## Cresce passando um pouco do ponto e volta (0..1).
func _pop(t: float) -> float:
	var u := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.7 * u * u * u + 1.7 * u * u


func _tick_party() -> void:
	for h in _heroes:
		var root: Node2D = h["root"]
		var goal: Vector2 = h["goal"]
		var u := clampf((_t - float(h["at"])) / 0.9, 0.0, 1.0)
		var from := Vector2(-120.0 if goal.x <= 640.0 else W + 120.0, goal.y)
		root.position = from.lerp(goal, u) - Vector2(0, sin(u * PI) * 170.0)
		if u >= 1.0:
			var b := absf(sin(_t * 4.6 + goal.x * 0.01))
			if h["i"] == _player and _t < 7.6 and _t > 5.0:
				b = 0.0
			root.position.y = goal.y - b * 26.0
			Avatars.set_pose(h, "jump" if b > 0.45 or h["i"] == _player and _t > 5.0 else "stand", h["i"])
		else:
			Avatars.set_pose(h, "jump", h["i"])
		if h["i"] == _player:
			# o trofeu desce do ceu e fica acima de quem venceu
			var d := clampf((_t - 4.4) / 2.2, 0.0, 1.0)
			d = 1.0 - pow(1.0 - d, 3.0)
			_trophy.position = Vector2(640.0, lerpf(-160.0, 270.0, d) + (root.position.y - goal.y) * d)
			_trophy.scale = Vector2.ONE * (0.72 + 0.02 * sin(_t * 5.0))
	_rays.position = _trophy.position
	_rays.rotation = _t * 0.35
	_title.scale = Vector2.ONE * _pop((_t - 0.5) / 0.7) if _t > 0.5 else Vector2.ZERO
	_title.position.y = 88.0 + sin(_t * 2.2) * 5.0
	if _t > 6.4 and not _landed:
		_landed = true
		Sound.play("record")
	var k := clampf((_t - 2.0) / 2.6, 0.0, 1.0)
	_count.text = "Parabéns, %s!   %d pontos   %d de %d estrelas" % [Players.name_of(_player), int(float(_score) * k), int(float(_stars) * k), _max_stars]


func _tick_credits(delta: float) -> void:
	var seg := int(_t / WORLD_LEN)
	if seg != _seg:
		_seg = seg
		for i in 3:
			var tex: Texture2D = load("res://cenarios/%s_%s.png" % [LAND[seg % LAND.size()], ["longe", "meio", "chao"][i]])
			_land[i].texture = tex
			_land[i].position.y = LAND_BOTTOM[i] - tex.get_height()
	# escurece rapidinho na troca de mundo
	var edge := fmod(_t, WORLD_LEN)
	_veil.color.a = maxf(clampf(1.0 - edge / 0.35, 0.0, 1.0), clampf(1.0 - (WORLD_LEN - edge) / 0.35, 0.0, 1.0))
	for i in 3:
		_land[i].region_rect = Rect2(_t * LAND_SPEED[i], 0, W, _land[i].texture.get_height())
	var id: String = Bosses.IDS[seg % Bosses.IDS.size()]
	_friend.texture = load("res://chefes/%s_idle%d.png" % [id, int(_t * 7.0) % 3])
	_friend.position.y = 610.0 - float(_friend.texture.get_height()) * 0.36 - absf(sin(_t * 7.0)) * 16.0
	for h in _heroes:
		var ph: float = _t * 1.1 + float(h["i"]) * 0.63
		var hop := fmod(ph, 2.6)
		var up := sin(clampf(hop / 0.75, 0.0, 1.0) * PI) * 120.0
		h["root"].position = Vector2(h["x"], 606.0 - up)
		Avatars.set_pose(h, "jump" if up > 4.0 else "run%d" % (int(_t * 11.0 + float(h["i"])) % 4), h["i"])
	_roll.position.y = 730.0 - _t * _roll_speed()


func _roll_speed() -> float:
	return (_roll_h + 760.0) / (WORLD_LEN * float(LAND.size()))


func _tick_the_end() -> void:
	var u := clampf((_t - 0.4) / 0.6, 0.0, 1.0)
	var y := lerpf(-200.0, 215.0, u * u)
	if u >= 1.0:
		var b := _t - 1.0
		y -= absf(sin(b * 7.0)) * 70.0 * exp(-b * 2.6)
		if not _landed:
			_landed = true
			Sound.play("smash")
			Sound.play("phase")
	_title.position.y = y
	for h in _heroes:
		var b := absf(sin(_t * 4.6 + float(h["i"]) * 0.8))
		h["root"].position = h["goal"] - Vector2(0, b * 46.0)
		Avatars.set_pose(h, "jump" if b > 0.4 else "stand", h["i"])


func _pressed() -> bool:
	for a in ["ok", "cancel", "jump", "duck"]:
		if Input.is_action_just_pressed(a):
			return true
	return false


## Devolve true quando a tela deve fechar.
func update(delta: float) -> bool:
	_t += delta
	_veil.color.a = clampf(1.0 - _t / 0.5, 0.0, 1.0)
	_tick_bursts(delta)
	_tick_confetti(delta)
	match _scene:
		Scene.PARTY:
			_tick_party()
			if _t > PARTY_LEN or (_t > 3.0 and _pressed()):
				_go(Scene.CREDITS)
		Scene.CREDITS:
			_tick_credits(delta)
			if _t > WORLD_LEN * float(LAND.size()) - 0.05 or (_t > 1.0 and _pressed()):
				_go(Scene.THE_END)
		Scene.THE_END:
			_tick_the_end()
			_hint.visible = _t > 2.0
			if _t > 2.0 and _pressed():
				closed.emit()
				return true
	return false
