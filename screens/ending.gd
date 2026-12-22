extends Node2D
## Festa do final: trofeu, toda a familia pulando e confete. Aparece ao vencer o ultimo chefao.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0
const CONFETTI := 60

var _dyn: Node2D
var _trophy: Node2D
var _heroes: Array = []
var _conf: Array = []
var _t := 0.0
var _hint: Label
var _player := 0


func setup() -> void:
	var bg := ShapeS.new()
	bg.painter = func(c: CanvasItem) -> void:
		c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W, 0), Vector2(W, 720), Vector2(0, 720)]),
			PackedColorArray([Color(0.20, 0.10, 0.48), Color(0.20, 0.10, 0.48), Color(0.95, 0.45, 0.55), Color(0.95, 0.45, 0.55)]))
		for i in 12:
			var a := TAU * float(i) / 12.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(640, 330), Vector2(640, 330) + Vector2(cos(a), sin(a)) * 900.0, Vector2(640, 330) + Vector2(cos(a + 0.24), sin(a + 0.24)) * 900.0]), Color(1, 0.95, 0.6, 0.10))
	add_child(bg)
	_dyn = Node2D.new()
	add_child(_dyn)
	_hint = UiKit.label("Aperte qualquer botão para continuar", 28, Color.WHITE, Vector2(0, 676), Vector2(W, 38))
	add_child(_hint)
	visible = false


func open(player: int, score: int, stars: int, max_stars: int, first: bool) -> void:
	_player = player
	_t = 0.0
	visible = true
	_hint.visible = false
	for ch in _dyn.get_children():
		ch.queue_free()
	_heroes.clear()
	_conf.clear()
	_dyn.add_child(UiKit.label("Parabéns, %s!" % Players.name_of(player), 92, Color(1, 0.88, 0.3), Vector2(0, 14), Vector2(W, 120)))
	_dyn.add_child(UiKit.label("Você venceu os 3 chefões e terminou o jogo!", 40, Color.WHITE, Vector2(0, 128), Vector2(W, 54)))
	_trophy = ShapeS.new()
	_trophy.painter = func(c: CanvasItem) -> void: Art.sticker_icon(c, "trophy")
	_trophy.position = Vector2(640, 300)
	_dyn.add_child(_trophy)
	_dyn.add_child(UiKit.label("%d pontos     Estrelas: %d de %d" % [score, stars, max_stars], 38, Color(1, 0.95, 0.6), Vector2(0, 580), Vector2(W, 50)))
	if first:
		_dyn.add_child(UiKit.label("Novidade: a Corrida Infinita foi liberada em Mais opções!", 30, Color.WHITE, Vector2(0, 630), Vector2(W, 42)))
	for i in Players.count():
		var h := Avatars.build_hero(i, _dyn, true)
		var s := Players.hero_scale(i) * (1.35 if i == player else 1.0)
		h["root"].scale = Vector2(s, s)
		_heroes.append(h)
	for i in CONFETTI:
		var r := ColorRect.new()
		r.size = Vector2(10, 16)
		r.color = Color.from_hsv(randf(), 0.7, 1.0)
		r.position = Vector2(randf() * W, randf() * -720.0)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dyn.add_child(r)
		_conf.append([r, randf_range(150.0, 330.0), randf() * TAU])


func close() -> void:
	visible = false


func update(delta: float) -> bool:
	_t += delta
	var ts := 3.0 + 0.25 * sin(_t * 3.0)
	_trophy.scale = Vector2(ts, ts)
	var others := 0
	for i in _heroes.size():
		var x := 640.0
		if i != _player:
			x = [250.0, 1030.0, 90.0, 1190.0][others % 4]
			others += 1
		else:
			x = 440.0
		var b := absf(sin(_t * 5.0 + float(i) * 0.8))
		_heroes[i]["root"].position = Vector2(x, 570.0 - b * 60.0)
		Avatars.set_pose(_heroes[i], "jump" if b > 0.4 else "stand", i)
	for c in _conf:
		var r: ColorRect = c[0]
		r.position += Vector2(sin(_t * 2.0 + c[2]) * 50.0, c[1]) * delta
		r.rotation += 3.0 * delta
		if r.position.y > 730.0:
			r.position = Vector2(randf() * W, -20.0)
	_hint.visible = _t > 3.0
	if _t > 3.0 and (Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("duck")):
		closed.emit()
		return true
	return false
