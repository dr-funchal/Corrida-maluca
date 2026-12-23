extends Node2D
## Desafios que machucam o chefao, usando so os dois botoes do jogo (pular e abaixar):
##   ball     devolver a bola dourada: pular quando ela entra no circulo
##   buckets  apagar o fogo: pegar baldes de agua (pulando ou abaixando) entre as bolas de fogo
##   arrows   repetir a sequencia de setas. Cada tecla certa vira um golpe na hora: para cima = salto que
##            lanca uma estrela na cabeca do chefao; para baixo = rasteira que manda fogo pelo chao.
##            Sequencia completa = voadora giratoria. Enquanto mostra as setas, o proprio chefao pula ou se abaixa.
##   mash     golpe final: apertar bem rapido para encher a barra (nao da para perder)
## Errar nunca tira vida: avisa por 'lost' e o chefao faz mais uma rodada.

signal won
signal lost
signal showed(dir: int)         # o chefao imita a seta mostrada (0 pula, 1 se abaixa)
signal struck(dir: int)         # um golpe acertou o chefao (0 alto, 1 baixo, 2 voadora)

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")

const GROUND_Y := 596.0
const HERO_X := 270.0
const SHOT_TIME := 0.30         # tempo do golpe ate o chefao
const DASH_AT := 0.30           # a voadora sai depois que o ultimo golpe acerta
const DASH_HIT := 0.68
const DASH_END := 1.35
const STAR := preload("res://icones/star.png")
const FLAME := preload("res://icones/flame.png")
const GOLD := Color(1.0, 0.86, 0.25)
const GREEN := Color(0.30, 0.85, 0.42)
const BLUE := Color(0.30, 0.62, 1.0)

var kind := ""                  # "" = nenhum desafio
var auto := false               # piloto automatico (demonstracao e testes)
var boss_pos := Vector2(1080, 400)
var hero_pos := Vector2(HERO_X, GROUND_Y)   # pes do heroi, atualizado pelo main

var _easy := false
var _level := 0                 # mundo (0..2)
var _t := 0.0
var _director
var _done_t := -1.0             # >= 0: comemorando antes de avisar 'won'
var _tries := 0
var _font: Font
# bola
var _ball := Vector2.ZERO
var _back := false
var _ball_wait := 0.0
# baldes
var _need := 3
var _got := 0
var _spawned := 0
var _spawn_t := 0.0
# setas
var _seq: Array = []
var _show_t := 0.0
var _showing := true
var _idx := 0
var _idle := 0.0
var _last_shown := -1
var _shots: Array = []          # golpes no ar: [direcao, tempo]
var _booms: Array = []          # explosoes: [posicao, tempo, cor, tamanho]
var _act := -1                  # movimento do heroi agora (0 cima, 1 baixo)
var _act_t := 0.0
var _dash_hit := false
# golpe final
var _bar := 0.0
var _auto_t := 0.0


func setup() -> void:
	_font = ThemeDB.fallback_font
	visible = false


## 'hits' = quantas vezes o chefao ja foi machucado (as sequencias vao crescendo).
func start(k: String, level: int, easy: bool, hits: int, director) -> void:
	kind = k
	_level = level
	_easy = easy
	_director = director
	_t = 0.0
	_done_t = -1.0
	_tries = 0
	_auto_t = 0.0
	_shots.clear()
	_booms.clear()
	_act = -1
	_dash_hit = false
	visible = true
	match k:
		"ball":
			_ball_wait = 0.8
			_back = false
			_ball = Vector2(-200, 0)
		"buckets":
			_need = 2 if easy else 3
			_got = 0
			_spawned = 0
			_spawn_t = 0.6
		"arrows":
			_seq.clear()
			var city := level >= 8 and level % 13 >= 8   # nas cidades: 5 ou 6 setas
			for i in (2 if easy else (mini(5 + hits / 3, 6) if city else clampi(2 + hits / 2, 2, 4))):
				_seq.append(randi() % 2)
			# pelo menos uma de cada, para nao virar so apertar o mesmo botao
			if not 0 in _seq or not 1 in _seq:
				_seq[_seq.size() - 1] = 1 - int(_seq[0])
			_begin_show()
		"mash":
			_bar = 0.0
	Events.boss_challenge.emit(k)
	queue_redraw()


func stop() -> void:
	kind = ""
	visible = false


## No golpe final o botao enche a barra em vez de pular.
func eats_jump() -> bool:
	return kind == "mash"


func bucket_taken() -> void:
	if kind != "buckets" or _done_t >= 0.0:
		return
	_got += 1
	if _got >= _need:
		_director.vanish()
		_win()


func _win() -> void:
	_done_t = 0.0


func _fail_try(max_tries: int) -> bool:
	_tries += 1
	Events.challenge_missed.emit()
	if _tries >= max_tries:
		stop()
		lost.emit()
		return true
	return false


func update(delta: float, sp: float) -> void:
	if kind == "":
		return
	_t += delta
	queue_redraw()
	_tick_strikes(delta)
	if _done_t >= 0.0:
		_done_t += delta
		if _done_t > (DASH_END + 0.05 if kind == "arrows" else 0.75):
			stop()
			won.emit()
		return
	var jump := Input.is_action_just_pressed("jump")
	var duck := Input.is_action_just_pressed("duck")
	match kind:
		"ball":
			_update_ball(delta, jump)
		"buckets":
			_update_buckets(delta, sp)
		"arrows":
			_update_arrows(delta, jump, duck)
		"mash":
			_update_mash(delta, jump)


# ------------------------------------------------------------------ bola dourada

func _window() -> Vector2:
	return Vector2(310.0, 310.0 + (290.0 if _easy else 210.0 - 15.0 * float(_level)))


func in_window() -> bool:
	return kind == "ball" and not _back and _ball_wait <= 0.0 and _ball.x >= _window().x and _ball.x <= _window().y


func _update_ball(delta: float, jump: bool) -> void:
	if _ball_wait > 0.0:
		_ball_wait -= delta
		if _ball_wait <= 0.0:
			_ball = boss_pos + Vector2(-120, 20)
		return
	if _back:
		_ball = _ball.move_toward(boss_pos, 1300.0 * delta)
		if _ball.distance_to(boss_pos) < 20.0:
			_win()
		return
	var v := (340.0 + 60.0 * float(_level)) * (0.72 if _easy else 1.0)
	_ball.x -= v * delta
	_ball.y = lerpf(GROUND_Y - 130.0, _ball.y, 0.98)
	if auto and _ball.x < (_window().x + _window().y) * 0.5:
		jump = in_window()
	if jump and in_window():
		_back = true
		Sound.play("star")
		return
	if _ball.x < 150.0:
		_back = false
		if not _fail_try(3):
			_ball_wait = 0.9
			_ball = Vector2(-200, 0)


# ---------------------------------------------------------------- baldes de agua

func _update_buckets(delta: float, sp: float) -> void:
	_spawn_t -= delta
	if _spawn_t > 0.0:
		return
	if _spawned >= _need + 3:
		var alive := false
		for it in _director.items:
			if it.kind == _director.K_BUCKET:
				alive = true
		if not alive:
			stop()
			Events.challenge_missed.emit()
			lost.emit()
		return
	# um no alto (pular sobre o fogo do chao), outro embaixo (abaixar sob o fogo que voa)
	_director.spawn_bucket(_spawned % 2 == 0, sp)
	_spawned += 1
	_spawn_t = 2.1 if _easy else 1.7 - 0.1 * float(_level)


# ------------------------------------------------------------- sequencia de setas

func _begin_show() -> void:
	_showing = true
	_show_t = -0.5
	_idx = 0
	_idle = 0.0
	_last_shown = -1


func _step() -> float:
	return 1.0 if _easy else 0.75


func _update_arrows(delta: float, jump: bool, duck: bool) -> void:
	if _showing:
		_show_t += delta
		var k := int(floorf(_show_t / _step())) if _show_t >= 0.0 else -1
		if k != _last_shown and k >= 0 and k < _seq.size():
			_last_shown = k
			showed.emit(int(_seq[k]))
			Sound.play("apple4" if int(_seq[k]) == 0 else "apple1")
		if _show_t >= _step() * float(_seq.size()) + 0.2:
			_showing = false
		return
	_idle += delta
	if auto and _idle > 0.5:
		jump = int(_seq[_idx]) == 0
		duck = not jump
	if jump or duck:
		var pressed := 0 if jump else 1
		_idle = 0.0
		if pressed == int(_seq[_idx]):
			Sound.play("zip")
			_idx += 1
			_act = pressed
			_act_t = 0.0
			_shots.append([pressed, 0.0])
			if _idx >= _seq.size():
				_win()
		elif not _fail_try(3):
			_begin_show()
	elif _idle > 5.0:
		_begin_show()   # demorou: mostra de novo, sem contar erro


func _tick_strikes(delta: float) -> void:
	_act_t += delta
	if _act_t > 0.38:
		_act = -1
	for b in _booms:
		b[1] += delta
	_booms = _booms.filter(func(b: Array) -> bool: return b[1] < 0.5)
	for sh in _shots:
		sh[1] += delta
		if sh[1] >= SHOT_TIME:
			_booms.append([_target(sh[0]), 0.0, GOLD if sh[0] == 0 else Color(1.0, 0.5, 0.15), 1.0 if kind == "arrows" else 0.6])
			Sound.play("smash" if kind == "arrows" else "land")
			struck.emit(sh[0])
	_shots = _shots.filter(func(x: Array) -> bool: return x[1] < SHOT_TIME)
	if kind == "arrows" and _done_t >= 0.0:
		if _done_t < DASH_AT and _done_t + delta >= DASH_AT:
			Sound.play("power")
		if _done_t >= DASH_HIT and not _dash_hit:
			_dash_hit = true
			_booms.append([boss_pos + Vector2(-50, 10), 0.0, GOLD, 2.4])
			Sound.play("smash")
			Sound.play("phase")
			struck.emit(2)


## Onde cada golpe acerta: cabeca ou pes do chefao.
func _target(dir: int) -> Vector2:
	return boss_pos + (Vector2(-50, -80) if dir == 0 else Vector2(-60, 150))


## Movimento do heroi durante a sequencia: {} ou {off, rot, pose}. So visual: a fisica continua igual.
func hero_move() -> Dictionary:
	if kind == "mash":
		if _done_t >= 0.0:
			return {"off": Vector2(20, -40), "rot": 0.0, "pose": "poder"}
		return {"off": Vector2(18.0, -46.0) * sin(_act_t / 0.38 * PI), "rot": 0.0, "pose": "cima"} if _act == 0 else {}
	if kind != "arrows":
		return {}
	if _done_t >= DASH_AT and _done_t < DASH_END:
		var goal := Vector2(boss_pos.x - HERO_X - 130.0, -150.0)
		if _done_t < DASH_HIT:
			var u := (_done_t - DASH_AT) / (DASH_HIT - DASH_AT)
			return {"off": goal * u + Vector2(0, -170.0 * sin(u * PI)), "rot": minf(u / 0.6, 1.0) * TAU, "pose": "jump" if u < 0.5 else "poder"}
		var v := (_done_t - DASH_HIT) / (DASH_END - DASH_HIT)
		return {"off": goal * (1.0 - v) + Vector2(0, -190.0 * sin(v * PI)), "rot": -v * TAU, "pose": "jump"}
	if _act == 0:
		return {"off": Vector2(24.0, -70.0 if auto else -20.0) * sin(_act_t / 0.38 * PI), "rot": -0.12, "pose": "cima"}
	if _act == 1:
		return {"off": Vector2(70.0 * sin(_act_t / 0.38 * PI), 0), "rot": 0.0, "pose": "baixo"}
	return {}


# ------------------------------------------------------------------- golpe final

func _update_mash(delta: float, jump: bool) -> void:
	if auto:
		_auto_t += delta
		if _auto_t > 0.18:
			_auto_t = 0.0
			jump = true
	# sozinha a barra quase nao anda, mas nunca trava
	_bar += delta * (0.05 if _easy else 0.02)
	if jump:
		_bar += 0.13 if _easy else 0.075
		_act = 0
		_act_t = 0.0
		if _shots.size() < 5:
			_shots.append([0, 0.0])
		Sound.play("apple%d" % clampi(1 + int(_bar * 4.0), 1, 4))
	if _bar >= 1.0:
		_bar = 1.0
		Sound.play("power")
		_win()


# ----------------------------------------------------------------------- desenho

func _text(txt: String, y: float, size: int, col: Color) -> void:
	var w := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(640.0 - w / 2.0, y)
	draw_string_outline(_font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 12, Color(0.16, 0.10, 0.34))
	draw_string(_font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Botao redondo com seta: dir 0 = para cima (pular), 1 = para baixo (abaixar), 2 = escondido (?).
func _button(p: Vector2, r: float, dir: int, col: Color) -> void:
	draw_circle(p + Vector2(0, 5), r + 5.0, Color(0.1, 0.06, 0.2, 0.6))
	draw_circle(p, r + 5.0, Color.WHITE)
	draw_circle(p, r, col)
	if dir == 2:
		var s := int(r * 1.3)
		var w := _font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		draw_string(_font, p + Vector2(-w / 2.0, r * 0.45), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color.WHITE)
		return
	var d := -1.0 if dir == 0 else 1.0
	draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.58, r * 0.02 * d), p + Vector2(r * 0.58, r * 0.02 * d), p + Vector2(0, r * 0.66 * d)]), Color.WHITE)
	draw_rect(Rect2(p.x - r * 0.2, p.y - (0.55 * r if d > 0.0 else 0.0), r * 0.4, r * 0.57), Color.WHITE)


func _draw() -> void:
	var pulse := 1.0 + 0.10 * sin(_t * 9.0)
	match kind:
		"ball":
			_draw_ball(pulse)
		"buckets":
			_text("Pegue a água para apagar o fogo!", 224, 40, Color.WHITE)
			for i in _need:
				draw_set_transform(Vector2(640.0 + (float(i) - float(_need - 1) / 2.0) * 96.0, 284), 0.0, Vector2(0.8, 0.8))
				Art.bucket(self)
				if i >= _got:
					draw_circle(Vector2.ZERO, 52.0, Color(0.14, 0.1, 0.3, 0.72))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if _done_t >= 0.0:
				_draw_water()
		"arrows":
			_draw_arrows(pulse)
			_draw_strikes()
		"mash":
			_draw_mash(pulse)
			_draw_strikes()


func _draw_ball(pulse: float) -> void:
	var win := _window()
	var c := Vector2((win.x + win.y) / 2.0, GROUND_Y - 130.0)
	var hot := in_window()
	_text("Devolva a bola dourada!", 224, 40, Color.WHITE)
	if not _back and _done_t < 0.0:
		draw_arc(c, (win.y - win.x) / 2.0, 0.0, TAU, 40, GREEN if hot else Color(1, 1, 1, 0.55), 10.0 if hot else 5.0)
		_button(Vector2(640, 310), 48.0 * (pulse * 1.15 if hot else 0.85), 0, GREEN if hot else Color(0.45, 0.42, 0.6))
	if _ball_wait <= 0.0 and _done_t < 0.0:
		draw_circle(_ball, 58.0 * pulse, Color(1.0, 0.85, 0.2, 0.30))
		draw_circle(_ball, 46.0, Color(0.95, 0.60, 0.08))
		draw_circle(_ball, 40.0, GOLD)
		draw_set_transform(_ball, _t * 5.0, Vector2(0.95, 0.95))
		Art.star(self)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_water() -> void:
	var from := Vector2(HERO_X + 40.0, GROUND_Y - 110.0)
	for i in 22:
		var k := clampf(_done_t * 1.9 - float(i) * 0.022, 0.0, 1.0)
		if k <= 0.0 or k >= 1.0:
			continue
		Art.drop(self, from.lerp(boss_pos + Vector2(0, float(i % 5) * 18.0 - 36.0), k) + Vector2(0, -170.0 * sin(k * PI)), 1.6)


func _draw_arrows(pulse: float) -> void:
	if _done_t >= DASH_AT:
		_text("SUPER GOLPE!", 224, 60, GOLD)
		return
	_text("Olhe o chefão..." if _showing else "Agora ataque!", 224, 40, Color.WHITE if _showing else GOLD)
	var n := _seq.size()
	for i in n:
		var p := Vector2(640.0 + (float(i) - float(n - 1) / 2.0) * 128.0, 316)
		var dir := int(_seq[i])
		var col := BLUE if dir == 0 else Color(1.0, 0.55, 0.2)
		if _done_t >= 0.0 or (not _showing and i < _idx):
			_button(p, 48.0, dir, GREEN)
		elif _showing:
			if i == _last_shown:
				_button(p, 56.0 * pulse, dir, col)
			elif i < _last_shown:
				_button(p, 44.0, dir, col.darkened(0.25))
			else:
				_button(p, 38.0, 2, Color(0.4, 0.38, 0.55))
		else:
			# os menores continuam vendo as setas; os maiores precisam lembrar
			_button(p, 50.0 * (pulse if i == _idx else 0.9), dir if _easy else 2, col if _easy else Color(0.45, 0.42, 0.62))


func _pic(tex: Texture2D, p: Vector2, size: float, rot: float, col: Color = Color.WHITE) -> void:
	draw_set_transform(p, rot, Vector2.ONE * size / 256.0)
	draw_texture(tex, Vector2(-128, -128), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Golpes voando, explosoes e o rastro da voadora.
func _draw_strikes() -> void:
	var hand := hero_pos + Vector2(50.0, -120.0)
	for sh in _shots:
		var goal := _target(sh[0])
		for k in range(6, -1, -1):   # rastro: posicoes um pouco antes
			var u := clampf(float(sh[1]) / SHOT_TIME - float(k) * 0.055, 0.0, 1.0)
			var fade := 1.0 - float(k) / 7.0
			if sh[0] == 0:
				var p := hand.lerp(goal, u) + Vector2(0, -150.0 * sin(u * PI))
				if k > 0:
					draw_circle(p, 34.0 * fade, Color(BLUE.lightened(0.4), 0.5 * fade))
				else:
					_pic(STAR, p, 120.0, _t * 16.0)
			else:
				var q := Vector2(lerpf(hand.x, goal.x, u), GROUND_Y - 34.0 - 26.0 * fade)
				_pic(FLAME, q, 60.0 + 80.0 * fade, 0.35, Color(1, 1, 1, fade))
	for b in _booms:
		var v: float = float(b[1]) / 0.5
		var r: float = (40.0 + 110.0 * sqrt(v)) * float(b[3])
		var col: Color = b[2]
		draw_circle(b[0], r * 0.75, Color(col, 0.75 * (1.0 - v) * (1.0 - v)))
		draw_circle(b[0], r * 0.45, Color(1, 1, 0.85, 0.9 * (1.0 - v) * (1.0 - v)))
		draw_arc(b[0], r, 0.0, TAU, 40, Color(1, 1, 1, 1.0 - v), 10.0 * (1.0 - v) + 1.0)
		for i in 10:
			var d := Vector2.from_angle(TAU * float(i) / 10.0 + 0.3)
			_pic(STAR, b[0] + d * r * 1.15, 46.0 * float(b[3]) * (1.0 - v * 0.6), v * 5.0 + float(i), Color(1, 1, 1, 1.0 - v))
	# energia juntando em volta do heroi a cada acerto
	if kind == "arrows" and not _showing and _done_t < DASH_AT and _idx > 0:
		for i in _idx * 3:
			var a := _t * 6.0 + TAU * float(i) / float(_idx * 3)
			draw_circle(hero_pos + Vector2(0, -85.0) + Vector2(cos(a) * 72.0, sin(a) * 96.0), 9.0, Color(GOLD, 0.9))


func _draw_mash(pulse: float) -> void:
	_text("GOLPE FINAL! Aperte bem rápido!", 224, 46, GOLD)
	_button(Vector2(640, 320), 56.0 * (1.0 + 0.16 * absf(sin(_t * 14.0))), 0, GREEN)
	draw_rect(Rect2(332, 402, 616, 48), Color(0.12, 0.08, 0.32, 0.9))
	draw_rect(Rect2(340, 410, 600.0 * _bar, 32), Color.from_hsv(0.13 - 0.13 * _bar, 0.85, 1.0))
	draw_rect(Rect2(332, 402, 616, 48), Color.WHITE, false, 5.0)
	if _done_t >= 0.0:
		var from := Vector2(HERO_X + 40.0, GROUND_Y - 100.0)
		var k := clampf(_done_t * 3.0, 0.0, 1.0)
		var to := from.lerp(boss_pos, k)
		draw_line(from, to, Color(1.0, 0.8, 0.2, 0.55), 70.0 * pulse)
		draw_line(from, to, Color(1.0, 0.95, 0.6), 38.0 * pulse)
		draw_line(from, to, Color.WHITE, 16.0)
		draw_circle(to, 60.0 * pulse, Color(1.0, 0.95, 0.6, 0.8))
