extends Node
## Voo livre: o heroi monta num foguete. Segurar "cima" sobe e soltar desce; ha argolas, macas e nuvens de raio.
## O main chama tick() e usa 'y' (altura do heroi, negativa) enquanto 'flying' for verdadeiro.

signal ringed(pos: Vector2)
signal bumped
signal ended(perfect: bool)

const GROUND_Y := 596.0
const HERO_X := 270.0
const TOP := -340.0
const LOW := -70.0
const SADDLE := Vector2(-14, -27)   # assento da sela, a partir do meio do foguete

var active := false
var flying := false
var y := 0.0
var goal_y := 0.0          # altura do proximo ponto do caminho (ajuda dos menores e piloto automatico)
var rings := 0
var total := 0
var _vy := 0.0
var _t := 0.0
var _len := 18.0
var _ease := 1.0
var _hard := 1.0
var _st := ""
var _next := 0.0           # distancia ate criar o proximo ponto
var _way := -200.0
var _director
var _things: Array = []    # {n, front, x, y, y0, amp, ph, ring, done}
var _obs_root: Node2D
var _fx_root: Node2D
var _rocket: Sprite2D
var _hero_root: Node2D
var _bar: Line2D          # guidao dourado, ate as maos de quem vai montado
var _seated := false


func setup(obs_root: Node2D, fx_root: Node2D, hero_root: Node2D, director) -> void:
	_hero_root = hero_root
	_obs_root = obs_root
	_fx_root = fx_root
	_director = director
	_rocket = Sprite2D.new()
	_rocket.texture = load("res://cenarios/foguete.png")
	_rocket.scale = Vector2(0.95, 0.95)
	_rocket.visible = false
	_bar = Line2D.new()
	_bar.width = 7.0
	_bar.default_color = Color(0.93, 0.68, 0.18)
	_bar.joint_mode = Line2D.LINE_JOINT_ROUND
	_bar.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_bar.end_cap_mode = Line2D.LINE_CAP_ROUND
	_rocket.add_child(_bar)
	fx_root.add_child(_rocket)


## seated: ha pose sentada, entao o foguete fica atras do heroi. hands: as maos a partir do assento, ja na escala do jogo.
func start(length: float, ease: float, hard: float, seated := false, hands := Vector2.ZERO) -> void:
	stop()
	_seated = seated
	var home := _hero_root if seated else _fx_root
	if _rocket.get_parent() != home:
		_rocket.reparent(home, false)
	if seated:
		home.move_child(_rocket, 0)
	_bar.visible = seated
	var grip := SADDLE + hands / _rocket.scale.x
	_bar.points = PackedVector2Array([Vector2(46, -30), grip + Vector2(3, 5), grip + Vector2(0, -5)])
	active = true
	_len = length
	_ease = ease
	_hard = hard
	_st = "wait"
	_t = 0.0
	y = 0.0
	_vy = 0.0
	rings = 0
	total = 0
	_way = -200.0
	_next = 0.0
	_director.hold = true


## O foguete ja esta embaixo do heroi (chegou pela historia): sobe sem esperar.
func board() -> void:
	_st = "mount"
	_t = 0.5
	flying = true
	_rocket.visible = true
	Sound.play("power")


## O heroi ja esta sentado no foguete?
func riding() -> bool:
	return _seated and flying and not (_st == "mount" and _t < 0.45)


func seat() -> Vector2:
	return _rocket.transform * SADDLE


func lean() -> float:
	return _rocket.rotation


func stop() -> void:
	for th in _things:
		th["n"].queue_free()
		if th["front"] != null:
			th["front"].queue_free()
	_things.clear()
	active = false
	flying = false
	if _rocket != null:
		_rocket.visible = false


func _sprite(tex: String, root: Node2D, sc: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/%s.png" % tex)
	s.scale = Vector2(sc, sc)
	s.position = Vector2(1600, 0)
	root.add_child(s)
	return s


## Um ponto do caminho: argola, macas ate ela e, longe do caminho, nuvens de raio.
func _waypoint(sp: float, gap: float) -> void:
	var before := _way
	var reach := 200.0 if _ease >= 0.8 else 110.0
	_way = clampf(_way + randf_range(-reach, reach), TOP + 20.0, LOW - 20.0)
	if absf(_way - before) < 60.0:
		_way = clampf(before + (90.0 if before < -200.0 else -90.0), TOP + 20.0, LOW - 20.0)
	var x := 1440.0
	var cy := GROUND_Y - 80.0 + _way
	var ring := _sprite("argola", _obs_root, 0.88)
	var front := _sprite("argola", _fx_root, 0.88)     # a metade da frente passa por cima do heroi
	front.region_enabled = true
	var ts := front.texture.get_size()
	front.region_rect = Rect2(0, 0, ts.x * 0.5, ts.y)
	front.offset = Vector2(-ts.x * 0.25, 0)
	_things.append({"n": ring, "front": front, "x": x, "y0": cy, "amp": 0.0, "ph": 0.0, "ring": true, "done": false})
	total += 1
	_director._spawn_item(0, x, cy)
	for i in range(1, 4):
		var k := float(i) / 4.0
		_director._spawn_item(0, x - gap * (1.0 - k), GROUND_Y - 80.0 + lerpf(before, _way, smoothstep(0.0, 1.0, k)))
	# nuvem do lado oposto ao caminho; com mais desafio, mais perto e balancando
	var room := lerpf(225.0, 190.0, clampf((_hard - 0.9) / 0.6, 0.0, 1.0)) if _ease >= 0.8 else 235.0
	var up := _way < -205.0
	var amp := 0.0 if _hard < 1.05 or _ease < 0.8 else 16.0
	var ny := cy + (room + amp) * (1.0 if up else -1.0)
	_things.append({"n": _sprite("raio", _obs_root, 0.70), "front": null, "x": x + randf_range(-40.0, 40.0), "y0": ny, "amp": amp, "ph": randf() * TAU, "ring": false, "done": false})
	if _hard >= 1.1 and _ease >= 0.8 and randf() < 0.5:   # uma no meio do trecho, do lado de la do caminho
		var my := GROUND_Y - 80.0 + (before + _way) * 0.5
		_things.append({"n": _sprite("raio", _obs_root, 0.62), "front": null, "x": x + gap * 0.5, "y0": my + (1.0 if (before + _way) * 0.5 < -205.0 else -1.0) * (190.0 + absf(_way - before) * 0.5), "amp": 0.0, "ph": 0.0, "ring": false, "done": false})


func tick(delta: float, sp: float, playing: bool, pressed: bool, dive: bool) -> void:
	if not active:
		return
	_t += delta
	match _st:
		"wait":   # espera os obstaculos passarem
			var clear := true
			for o in _director.obstacles:
				if o.x > HERO_X - 110.0 and not o.dead:
					clear = false
			if clear or _t > 6.0:
				_st = "mount"
				_t = 0.0   # entra de lado nos primeiros 0,5 s e depois sobe
				flying = true
				_rocket.visible = true
				Sound.play("power")
		"mount":
			y = lerpf(0.0, -190.0, smoothstep(0.0, 1.0, (_t - 0.5) / 0.9))
			if _t >= 1.4:
				_st = "fly"
				_t = 0.0
				_vy = -60.0
		"fly":
			_fly(delta, sp, pressed, dive)
		"land":
			y = move_toward(y, 0.0, 330.0 * delta)
			_vy = 0.0
			if y >= 0.0:
				flying = false
				_st = "leave"
				_t = 0.0
				_director.hold = false
				ended.emit(total > 0 and rings == total)
		"leave":
			_rocket.position += Vector2(900.0, -520.0 * _t) * delta
			_rocket.rotation = -0.5 * minf(_t, 1.0)
			if _t > 1.6:
				stop()
				return
	if flying:
		_rocket.position = Vector2(HERO_X + 6.0 - (300.0 * (1.0 - minf(_t / 0.5, 1.0)) if _st == "mount" else 0.0), GROUND_Y + y + 14.0 + sin(_t * 7.0) * 3.0)
		_rocket.rotation = clampf(_vy / 1500.0, -0.28, 0.28)
	_move(delta, sp, playing)


func _fly(delta: float, sp: float, pressed: bool, dive: bool) -> void:
	goal_y = _goal()
	if pressed:
		_vy -= 1700.0 * delta
	elif dive:
		_vy += 2000.0 * delta
	elif _ease < 0.8:   # os menores: solto, o foguete procura sozinho o caminho
		_vy = move_toward(_vy, clampf((goal_y - y) * 2.0, -190.0, 190.0), 900.0 * delta)
	else:
		_vy += 1150.0 * delta
	_vy = clampf(_vy, -430.0, 400.0)
	y += _vy * delta
	if y < TOP or y > LOW:
		y = clampf(y, TOP, LOW)
		_vy = 0.0
	var gap := maxf(sp * (1.25 if _ease >= 0.8 else 1.6), 560.0)
	_next -= sp * delta
	if _next <= 0.0 and _t < _len - 1300.0 / maxf(sp, 300.0):
		_next = gap
		_waypoint(sp, gap)
	if _t >= _len and _things.is_empty():
		_st = "land"
		_t = 0.0


func _goal() -> float:
	var best := 1e9
	var g := -200.0
	for th in _things:
		if th["ring"] and th["x"] > HERO_X - 10.0 and th["x"] < best:
			best = th["x"]
			g = th["y0"] - GROUND_Y + 80.0
	return g


func _move(delta: float, sp: float, playing: bool) -> void:
	var hc := Vector2(HERO_X, GROUND_Y - 80.0 + y)
	var i := _things.size() - 1
	while i >= 0:
		var th: Dictionary = _things[i]
		th["x"] -= sp * delta
		var p := Vector2(th["x"], th["y0"] + sin(_t * 2.6 + th["ph"]) * th["amp"])
		th["n"].position = p
		if th["front"] != null:
			th["front"].position = p
		if playing and flying and not th["done"]:
			if th["ring"]:
				if th["x"] <= HERO_X:
					th["done"] = true
					if absf(p.y - hc.y) < 100.0:
						rings += 1
						th["n"].modulate = Color(1.5, 1.5, 1.2)
						ringed.emit(p)
			elif absf(p.x - hc.x) < 80.0 and absf(p.y - hc.y) < 78.0:
				th["done"] = true
				th["n"].modulate = Color(1.6, 1.6, 1.0)
				bumped.emit()
		if th["x"] < -220.0:
			th["n"].queue_free()
			if th["front"] != null:
				th["front"].queue_free()
			_things.remove_at(i)
		i -= 1
