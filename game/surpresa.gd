extends Node
## Galinha maluca (fases 1 a 5): ela passa numa banheira e solta um ovo de ouro; quem pega o ovo
## ganha 10 segundos de maluquice (uma por cenario), sem perder vida.

signal say(line: String, text: String)
signal burst(pos: Vector2, color: Color)

const GROUND_Y := 596.0
const HERO_X := 270.0
const DURATION := 10.0
const LINES := [["hist_vacas", "Chuva de vacas!"], ["hist_cactos", "Cactos roqueiros!"], ["hist_bola", "Bola de neve gigante!"],
	["hist_balao", "Virou um balão!"], ["hist_porcos", "O disco dos porquinhos!"]]

var done := false           # ja passou nesta fase
var _st := ""               # "", voa, ovo, racha, festa, fim
var _t := 0.0
var _biome := 0
var _level := 2             # 0 facil: ovo baixo; 1: um pulo; 2: pulo duplo
var _spawn := 0.0
var _n := 0
var _director
var _fx: Node2D
var _back: Node2D
var _hen: Sprite2D
var _egg: Sprite2D
var _big: Sprite2D          # bola de neve ou disco
var _extras: Array = []     # [sprite, velocidade, tipo, idade]
var _tex: Dictionary = {}


func setup(back_root: Node2D, fx_root: Node2D, director) -> void:
	_director = director
	_back = back_root
	_fx = fx_root
	_hen = _sprite(_fx)
	_egg = _sprite(_fx)
	_big = _sprite(_fx)


func _pic(n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = load("res://cenarios/%s.png" % n)
	return _tex[n]


func _sprite(root: Node2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.visible = false
	root.add_child(s)
	return s


func busy() -> bool:
	return _st != ""


## A maluquice esta valendo (nada machuca).
func on() -> bool:
	return _st == "festa"


func floating() -> bool:
	return on() and _biome >= 3


func float_y() -> float:
	return (-185.0 if _biome == 3 else -105.0) + sin(_t * 3.0) * 34.0


func upside() -> bool:
	return on() and _biome == 4


## quanto o desenho do heroi sobe (dentro da bola de neve, a cabeca fica de fora)
func lift() -> float:
	return 74.0 if on() and _biome == 2 else 0.0


func squash() -> Vector2:
	if on() and _biome == 3:
		var k := minf(_t * 3.0, 1.0)
		return Vector2.ONE.lerp(Vector2(1.6 + 0.06 * sin(_t * 8.0), 1.3 - 0.05 * sin(_t * 8.0)), k)
	return Vector2.ONE


func stop() -> void:
	if _st != "" and _director != null:
		_director.hold = false
	_st = ""
	for s in [_hen, _egg, _big]:
		if s != null:
			s.visible = false
	for e in _extras:
		(e[0] as Sprite2D).queue_free()
	_extras.clear()


func reset() -> void:
	stop()
	done = false


func start(biome: int, level: int) -> void:
	done = true
	_biome = biome
	_level = level
	_st = "voa"
	_t = 0.0
	_director.hold = true
	_hen.texture = _pic("galinha_0")
	_hen.position = Vector2(1420.0, 215.0)
	_hen.visible = true
	_egg.visible = false
	say.emit("hist_galinha", "Olha a galinha maluca!")


## 'hero': retangulo do heroi; 'auto': demonstracao e teste automatico sempre pegam o ovo.
func tick(delta: float, sp: float, hero: Rect2, auto: bool) -> void:
	_t += delta
	_move_extras(delta, sp)
	if _hen.visible:
		_hen.position.x -= (330.0 if _st == "voa" else 520.0) * delta
		_hen.position.y = 215.0 + sin(_t * 5.0 + _hen.position.x * 0.01) * 26.0
		_hen.rotation = sin(_t * 7.0) * 0.07
		if _hen.position.x < -220.0:
			_hen.visible = false
	match _st:
		"voa":
			if _hen.position.x < 1020.0:
				_hen.texture = _pic("galinha_1")
			if _hen.position.x < 830.0:
				_hen.texture = _pic("galinha_2")
				_st = "ovo"
				_t = 0.0
				_egg.texture = _pic("ovo_0")
				_egg.position = _hen.position + Vector2(20.0, 60.0)
				_egg.scale = Vector2.ONE
				_egg.visible = true
				Sound.play("blip")
				say.emit("hist_ovo", "Pegue o ovo dourado!")
		"ovo":
			var rest: float = GROUND_Y - (56.0 if auto else [56.0, 205.0, 335.0][_level])
			_egg.position.y = move_toward(_egg.position.y, rest + sin(_t * 6.0) * 10.0, 420.0 * delta)
			_egg.position.x -= minf(sp * 0.6, 340.0) * delta
			_egg.rotation = sin(_t * 8.0) * 0.18
			var area := hero.grow(34.0)
			if area.has_point(_egg.position):
				_st = "racha"
				_t = 0.0
				_egg.texture = _pic("ovo_1")
				_egg.rotation = 0.0
				Sound.play("shield")
			elif _egg.position.x < -80.0:
				stop()
		"racha":
			_egg.scale = Vector2.ONE * (1.0 + _t * 1.2)
			if _t > 0.4:
				_begin()
		"festa":
			if _egg.visible:
				_egg.modulate.a = 1.0 - _t * 2.0
				_egg.scale = Vector2.ONE * (1.0 + _t * 2.0)
				_egg.visible = _t < 0.5
			_party(delta, sp, hero)
			if _t > DURATION:
				_end()
		"fim":
			if _biome == 2 and _big.visible:
				_big.scale = Vector2.ONE * (1.3 + _t)
				_big.modulate.a = 1.0 - _t * 1.6
			else:
				_big.position.y -= 700.0 * delta
			if _t > 0.7:
				stop()


func _begin() -> void:
	_st = "festa"
	_t = 0.0
	_spawn = 0.0
	_n = 0
	_egg.texture = _pic("ovo_2")
	_egg.scale = Vector2.ONE
	_director.hold = _biome != 2     # a bola de neve precisa de coisas para derrubar
	Sound.play("whistle")
	say.emit(LINES[_biome][0], "Surpresa maluca!\n%s" % LINES[_biome][1])
	for i in 5:
		burst.emit(Vector2(randf_range(200.0, 1080.0), randf_range(150.0, 420.0)), Color.from_hsv(randf(), 0.7, 1.0))
	_big.modulate.a = 1.0
	_big.scale = Vector2.ONE
	_big.region_enabled = false
	if _biome == 2:
		var t := _pic("boneco_0")
		_big.texture = t
		_big.region_enabled = true   # so do cachecol para baixo: a cabeca fica de fora
		_big.region_rect = Rect2(0, t.get_height() * 0.42, t.get_width(), t.get_height() * 0.58)
		_big.scale = Vector2.ONE * 1.35
		_big.visible = true
	elif _biome == 4:
		_big.texture = _pic("disco_1")
		_big.position = Vector2(HERO_X + 30.0, -140.0)
		_big.visible = true


func _party(delta: float, _sp: float, hero: Rect2) -> void:
	_spawn -= delta
	match _biome:
		0:   # chuva de vacas
			if _spawn <= 0.0 and _t < DURATION - 2.0:
				_spawn = 0.55
				_add("vaca_%d" % (_n % 2), Vector2(randf_range(420.0, 1400.0), -110.0), Vector2(-90.0, randf_range(230.0, 320.0)), "vaca", _fx)
		1:   # cactos roqueiros atras do heroi
			if _spawn <= 0.0 and _t < DURATION - 1.0:
				_spawn = 0.75
				_add("cacto_%d" % (_n % 3), Vector2(1400.0, GROUND_Y - 72.0), Vector2(-260.0, 0.0), "cacto", _back)
		2:
			_big.position = Vector2(HERO_X + sin(_t * 9.0) * 4.0, GROUND_Y - _big.region_rect.size.y * _big.scale.y * 0.5 + 6.0)
			_big.rotation = sin(_t * 11.0) * 0.06
		3, 4:
			if _spawn <= 0.0 and _t < DURATION - 1.5:
				_spawn = 1.1
				_director._apple_row(1400.0, 5, GROUND_Y - 230.0)
				if _biome == 4:
					_add("porco", Vector2(1400.0, randf_range(170.0, 440.0)), Vector2(randf_range(-260.0, -170.0), 0.0), "porco", _back)
			if _biome == 4:
				_big.position = _big.position.move_toward(Vector2(HERO_X + 30.0, maxf(270.0, hero.position.y - 130.0)), 500.0 * delta)


func _add(n: String, pos: Vector2, vel: Vector2, kind: String, root: Node2D) -> void:
	var s := _sprite(root)
	s.texture = _pic(n)
	s.position = pos
	s.visible = true
	_extras.append([s, vel, kind, 0.0])
	_n += 1


func _move_extras(delta: float, _sp: float) -> void:
	for i in range(_extras.size() - 1, -1, -1):
		var e: Array = _extras[i]
		var s: Sprite2D = e[0]
		var v: Vector2 = e[1]
		e[3] += delta
		s.position += v * delta
		match e[2]:
			"vaca":
				if s.position.y >= GROUND_Y - 56.0 and v.y > 0.0:   # caiu: vira bola e quica
					if s.texture != _pic("vaca_2"):
						s.texture = _pic("vaca_2")
						Sound.play("blip")
						if on():
							_director._apple_row(1360.0, 3, GROUND_Y - 44.0)
					v = Vector2(-220.0, -560.0)
				if s.texture == _pic("vaca_2"):
					v.y += 1500.0 * delta
					s.rotation += 5.0 * delta
				else:
					s.rotation = sin(e[3] * 4.0) * 0.2
				e[1] = v
			"cacto":
				s.position.y = GROUND_Y - 72.0 - absf(sin(e[3] * 7.0)) * 46.0
				s.rotation = sin(e[3] * 7.0) * 0.16
			"porco":
				s.rotation += 2.0 * delta
				s.position.y += sin(e[3] * 4.0) * 40.0 * delta
		if s.position.x < -220.0 or s.position.y > 900.0:
			s.queue_free()
			_extras.remove_at(i)


func _end() -> void:
	_st = "fim"
	_t = 0.0
	_director.hold = false
	_egg.visible = false
	_egg.modulate.a = 1.0
	Sound.play("blip")
	if _biome == 2:
		_big.region_enabled = false
		_big.texture = _pic("boneco_1")
		_big.position = Vector2(HERO_X, GROUND_Y - 110.0)
		_big.rotation = 0.0
	for i in 4:
		burst.emit(Vector2(HERO_X + randf_range(-70.0, 70.0), GROUND_Y - randf_range(60.0, 240.0)), Color.from_hsv(randf(), 0.7, 1.0))
