extends Node2D
## Mapa da aventura: 15 fases em 3 mundos, com o castelo do chefao no fim de cada um.
## Modo "escolher" (antes de correr): esquerda/direita trocam entre os mundos ja abertos.
## Modo "viajar" (entre fases): o heroi pula ate a proxima fase e a corrida continua sozinha.

signal go(phase: int)
signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const Biomes = preload("res://data/biomes.gd")
const Bosses = preload("res://data/bosses.gd")
const Worlds = preload("res://data/worlds.gd")

const W := 1280.0
const TRAVEL := 1.3

var travelling := false
var _dyn: Node2D
var _hero: Dictionary = {}
var _title: Label
var _hint: Label
var _player := 0
var _open_worlds := 1
var _world := 0
var _from := 0
var _to := 0
var _t := 0.0


func setup() -> void:
	var bg := ShapeS.new()
	bg.painter = _paint_bg
	add_child(bg)
	_dyn = Node2D.new()
	add_child(_dyn)
	_title = UiKit.label("", 50, Color(1, 0.88, 0.35), Vector2(0, 8), Vector2(W, 66))
	add_child(_title)
	_hint = UiKit.label("", 28, Color.WHITE, Vector2(0, 672), Vector2(W, 40))
	add_child(_hint)
	visible = false


## Posicao da fase na trilha (vai, volta e vai: o caminho faz curvas).
static func node_pos(phase: int) -> Vector2:
	var w := phase / Worlds.PER_WORLD
	var k := phase % Worlds.PER_WORLD
	if w % 2 == 1:
		k = Worlds.PER_WORLD - 1 - k
	return Vector2(190.0 + float(k) * 225.0, 590.0 - float(w) * 200.0 + (12.0 if k % 2 == 1 else -8.0))


static func _paint_bg(c: CanvasItem) -> void:
	var bands := [Color(0.16, 0.13, 0.42), Color(0.92, 0.55, 0.42), Color(0.45, 0.78, 0.52)]
	c.draw_rect(Rect2(0, 0, W, 720), bands[0])
	c.draw_rect(Rect2(0, 278, W, 442), bands[1])
	c.draw_rect(Rect2(0, 478, W, 242), bands[2])
	for i in 24:
		c.draw_circle(Vector2(fmod(float(i) * 197.0, W), 76.0 + fmod(float(i) * 53.0, 190.0)), 2.0 + float(i % 2), Color(1, 1, 1, 0.6))
	for i in 16:
		c.draw_circle(Vector2(float(i) * 86.0, 720.0), 34.0, Color(0.36, 0.68, 0.42))
	var pts := PackedVector2Array()
	for p in Worlds.TOTAL:
		pts.append(node_pos(p))
	c.draw_polyline(pts, Color(0.30, 0.20, 0.30, 0.55), 26.0)
	c.draw_polyline(pts, Color(1.0, 0.90, 0.65), 16.0)
	for p in pts:
		c.draw_circle(p, 13.0, Color(0.30, 0.20, 0.30, 0.55))


static func _paint_node(c: CanvasItem, col: Color, done: bool, reached: bool) -> void:
	c.draw_circle(Vector2(0, 4), 37.0, Color(0.1, 0.06, 0.2, 0.5))
	c.draw_circle(Vector2.ZERO, 36.0, Color.WHITE if reached else Color(0.5, 0.48, 0.6))
	c.draw_circle(Vector2.ZERO, 29.0, col if reached else col.lerp(Color(0.35, 0.33, 0.45), 0.7))
	if done:
		c.draw_polyline(PackedVector2Array([Vector2(-13, 0), Vector2(-3, 11), Vector2(15, -12)]), Color.WHITE, 8.0)


static func _paint_castle(c: CanvasItem, beaten: bool) -> void:
	var col := Color(0.62, 0.60, 0.74) if not beaten else Color(0.98, 0.82, 0.35)
	var dk := col.darkened(0.3)
	c.draw_rect(Rect2(-46, -50, 92, 56), col)
	for x in [-62.0, 34.0]:
		c.draw_rect(Rect2(x, -78, 28, 84), dk)
		Art.tri(c, Vector2(x - 6.0, -78), Vector2(x + 14.0, -112), Vector2(x + 34.0, -78), Color(0.88, 0.28, 0.36))
	for k in 3:
		c.draw_rect(Rect2(-32.0 + float(k) * 24.0, -62, 14, 14), col)


func _fill(reached: int) -> void:
	for ch in _dyn.get_children():
		ch.queue_free()
	for p in Worlds.TOTAL:
		var pos := node_pos(p)
		var done := Save.phase_stars(_player, p) & 1 != 0
		var col: Color = Biomes.LIST[p % Biomes.count()]["g_top"]
		if p % Biomes.count() == 2:
			col = Color(0.50, 0.74, 0.96)
		if Worlds.is_boss(p):
			var cs := ShapeS.new()
			cs.painter = _paint_castle.bind(done)
			cs.position = pos + Vector2(0, -26)
			_dyn.add_child(cs)
			var path := "res://chefes/%s_idle0.png" % Bosses.IDS[Bosses.idx(p / Worlds.PER_WORLD)]
			if ResourceLoader.exists(path):
				var spr := Sprite2D.new()
				spr.texture = load(path)
				spr.scale = Vector2(0.24, 0.24)
				spr.position = pos + Vector2(92, -56)
				if done:
					spr.modulate = Color(0.55, 0.55, 0.65, 0.75)
				_dyn.add_child(spr)
		var n := ShapeS.new()
		n.painter = _paint_node.bind(col, done, done or p <= reached)
		n.position = pos
		_dyn.add_child(n)
		if not done:
			_dyn.add_child(UiKit.label(str(p + 1), 32, Color.WHITE, pos + Vector2(-40, -24), Vector2(80, 46)))
		var got := Save.star_count(_player, p)
		for s in 3:
			var st := ShapeS.new()
			st.painter = func(c: CanvasItem) -> void: Art.star(c)
			st.scale = Vector2(0.36, 0.36)
			st.position = pos + Vector2(-27.0 + float(s) * 27.0, 50.0)
			if s >= got:
				st.modulate = Color(0.12, 0.1, 0.25, 0.55)
			_dyn.add_child(st)
	_hero = Avatars.build_hero(_player, _dyn, true)
	var hs := Players.hero_scale(_player) * 0.62
	_hero["root"].scale = Vector2(hs, hs)


## Antes de correr: escolhe em qual mundo aberto comecar (o ultimo ja vem marcado).
func open_pick(player: int) -> void:
	travelling = false
	_player = player
	_t = 0.0
	_open_worlds = Save.worlds_open(player)
	_world = _open_worlds - 1
	visible = true
	_fill(_world * Worlds.PER_WORLD)
	_refresh_pick()


func _refresh_pick() -> void:
	_title.text = Worlds.NAMES[_world]
	_hint.text = "Botão A: correr!     Setas: trocar de mundo     B: voltar" if _open_worlds > 1 else "Botão A: correr!     B: voltar"
	_from = _world * Worlds.PER_WORLD
	_to = _from


## Entre fases: o heroi vai de 'from' ate 'to' e a corrida segue.
func open_travel(player: int, from: int, to: int) -> void:
	travelling = true
	_player = player
	_t = 0.0
	_from = from
	_to = to
	visible = true
	_fill(to)
	var left := Worlds.PER_WORLD - 1 - to % Worlds.PER_WORLD
	_title.text = "Fase %d: %s" % [to + 1, Biomes.name_of(to)]
	if left == 0:
		_hint.text = "Chegou o castelo do chefão: %s!" % Bosses.name_of(to / Worlds.PER_WORLD)
	elif to % Worlds.PER_WORLD == 0:
		_hint.text = "%s! Mais difícil e com desafios novos!" % Worlds.NAMES[to / Worlds.PER_WORLD]
	else:
		_hint.text = "Falta%s %d fase%s para o castelo do chefão!" % ["" if left == 1 else "m", left, "" if left == 1 else "s"]


func close() -> void:
	visible = false


func update(delta: float) -> bool:
	_t += delta
	var k := clampf((_t - 0.4) / TRAVEL, 0.0, 1.0) if travelling else 1.0
	var p := node_pos(_from).lerp(node_pos(_to), k)
	var hop := absf(sin(k * PI * 3.0)) * 46.0 if travelling and k < 1.0 else absf(sin(_t * 5.0)) * 14.0
	var rt: Node2D = _hero["root"]
	rt.position = p + Vector2(0, -20.0 - hop)
	Avatars.set_pose(_hero, "jump" if hop > 12.0 else "stand", _player)
	if travelling:
		if _t > 2.9 or (_t > 0.9 and Input.is_action_just_pressed("jump")):
			go.emit(_to)
			return true
		return false
	if _t < 0.25:
		return false
	if Input.is_action_just_pressed("left") and _world > 0:
		_world -= 1
		Sound.play("blip")
		_refresh_pick()
	elif Input.is_action_just_pressed("right") and _world < _open_worlds - 1:
		_world += 1
		Sound.play("blip")
		_refresh_pick()
	elif Input.is_action_just_pressed("jump"):
		go.emit(_to)
		return true
	elif Input.is_action_just_pressed("cancel"):
		closed.emit()
		return true
	return false
