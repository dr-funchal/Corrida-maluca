extends Node
## Tiro ao alvo sem armas: um canhao de bolinhas de tenis (ou de agua) ao lado do heroi. Cima e baixo
## escolhem a altura, OK atira. Errar nao tira vida. Os menores so apertam OK: a mira vai sozinha.

signal popped(pos: Vector2)
signal ended(hits: int, total: int)

const ShapeS = preload("res://shape.gd")
const GROUND_Y := 596.0
const HERO_X := 270.0
const LANES := [-330.0, -200.0, -75.0]   # alturas, a partir do chao

var active := false
var hits := 0
var total := 0
var lane := 1
var water := false
var _t := 0.0
var _len := 20.0
var _ease := 1.0
var _spawn := 0.0
var _cool := 0.0
var _last := 1
var _targets: Array = []    # {n, x, lane, hit, t}
var _shots: Array = []      # {n, x, lane}
var _root: Node2D
var _cannon: Sprite2D
var _aim: ShapeS


func setup(obs_root: Node2D, fx_root: Node2D) -> void:
	_root = fx_root
	_cannon = Sprite2D.new()
	_cannon.visible = false
	obs_root.add_child(_cannon)
	_aim = ShapeS.new()
	_aim.painter = func(c: CanvasItem) -> void:
		c.draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 28, Color(0.2, 0.1, 0.3), 12.0, true)
		c.draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 28, Color(1.0, 0.85, 0.2), 6.0, true)
		for i in 4:
			var d := Vector2.from_angle(PI * 0.5 * i)
			c.draw_line(d * 20.0, d * 46.0, Color(1.0, 0.85, 0.2), 6.0)
	_aim.visible = false
	fx_root.add_child(_aim)


func start(length: float, ease: float, use_water: bool) -> void:
	stop()
	active = true
	water = use_water
	_len = length
	_ease = ease
	_t = 0.0
	_spawn = 0.4
	_cool = 0.3
	hits = 0
	total = 0
	lane = 1
	_cannon.texture = load("res://cenarios/%s.png" % ("canhao_agua" if water else "canhao_bolas"))
	_cannon.position = Vector2(HERO_X + 105.0, GROUND_Y + 12.0 - _cannon.texture.get_height() * 0.5)
	_cannon.visible = true
	_aim.visible = true


func stop() -> void:
	active = false
	for a in [_targets, _shots]:
		for e in a:
			e["n"].queue_free()
		a.clear()
	if _cannon != null:
		_cannon.visible = false
		_aim.visible = false


func _sprite(tex: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/%s.png" % tex)
	_root.add_child(s)
	return s


func _new_target() -> void:
	var l := (_last + 1 + randi() % 2) % 3
	_last = l
	var tex: String = "tocha" if water else ["balao", "alvo", "fruta"][randi() % 3]
	var n := _sprite(tex)
	n.position = Vector2(1420, GROUND_Y + LANES[l])
	_targets.append({"n": n, "x": 1420.0, "lane": l, "hit": false, "t": 0.0})
	total += 1


func tick(delta: float, auto: bool) -> void:
	if not active:
		return
	_t += delta
	_cool -= delta
	_spawn -= delta
	if _spawn <= 0.0 and _t < _len - 3.5:
		_spawn = 1.5 if _ease >= 0.8 else 2.1
		_new_target()
	var first := {}
	for tg in _targets:
		if not tg["hit"] and tg["x"] > HERO_X + 180.0 and (first.is_empty() or tg["x"] < first["x"]):
			first = tg
	if Input.is_action_just_pressed("nav_up"):
		lane = maxi(lane - 1, 0)
		Sound.play("blip")
	if Input.is_action_just_pressed("nav_down"):
		lane = mini(lane + 1, 2)
		Sound.play("blip")
	if (_ease < 0.8 or auto) and not first.is_empty():
		lane = first["lane"]
	var fire: bool = Input.is_action_just_pressed("ok") or (auto and not first.is_empty() and first["x"] < 1100.0)
	if fire and _cool <= 0.0:
		_cool = 0.35
		var p := _sprite("jato" if water else "bolinha")
		p.position = Vector2(HERO_X + 160.0, GROUND_Y + LANES[lane])
		_shots.append({"n": p, "x": HERO_X + 160.0, "lane": lane})
		Sound.play("jump")
	_aim.position = _aim.position.lerp(Vector2(HERO_X + 215.0, GROUND_Y + LANES[lane]), minf(1.0, 18.0 * delta))
	var i := _shots.size() - 1
	while i >= 0:
		var s: Dictionary = _shots[i]
		s["x"] += 1100.0 * delta
		s["n"].position.x = s["x"]
		if not water:
			s["n"].rotation += 12.0 * delta
		var gone: bool = s["x"] > 1400.0
		for tg in _targets:
			if not gone and not tg["hit"] and tg["lane"] == s["lane"] and absf(tg["x"] - s["x"]) < 60.0:
				gone = true
				tg["hit"] = true
				hits += 1
				if water:
					tg["n"].texture = load("res://cenarios/tocha_apagada.png")
				popped.emit(tg["n"].position)
		if gone:
			s["n"].queue_free()
			_shots.remove_at(i)
		i -= 1
	i = _targets.size() - 1
	while i >= 0:
		var tg: Dictionary = _targets[i]
		tg["x"] -= 270.0 * (1.0 if _ease >= 0.8 else 0.75) * delta
		var n: Sprite2D = tg["n"]
		n.position.x = tg["x"]
		if tg["hit"]:
			tg["t"] += delta
			if not water:   # estoura
				n.scale = Vector2.ONE * (1.0 + tg["t"] * 3.0)
				n.modulate.a = 1.0 - tg["t"] * 4.0
		if tg["x"] < -120.0 or (tg["hit"] and not water and tg["t"] > 0.25):
			n.queue_free()
			_targets.remove_at(i)
		i -= 1
	if _t >= _len and _targets.is_empty():
		var h := hits
		var all := total
		stop()
		ended.emit(h, all)
