extends Node2D
## Chefao do fim de cada mundo. A luta alterna:
##   1) ataque: padroes de obstaculos e golpes proprios de cada chefao;
##   2) desafio (game/challenge.gd): devolver a bola, apagar o fogo ou repetir a sequencia.
##      Acertar machuca o chefao; errar nao tira vida, mas ele ri e ataca de novo.
## No ultimo ponto de vida do Golem e da Fera os tres desafios vem em seguida.
## Sem vida, ele fica tonto e a crianca da o golpe final (apertar bem rapido).

signal defeated
signal damaged(hp_left: int)
signal missed

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Bosses = preload("res://data/bosses.gd")

const GROUND_Y := 596.0
const HERO_X := 270.0
const STAND_X := 1080.0
## padroes longos ou com perigos do cenario ficam fora da luta
const EXCLUDE := ["vao", "caixote", "parede", "single", "gauntlet", "marathon", "jumpduck", "meteor", "meteor_run", "ice", "jelly", "hole", "holes", "hopper", "hops", "crossfire", "sequencia"]

var active := false
var hp := 3
var max_hp := 3
var hard := false              # quem esta indo bem enfrenta um golpe a mais por rodada
var regen := false             # no dificil, um erro devolve uma vida a qualquer chefao
var challenge                  # game/challenge.gd, ligado pelo main

var _cycle := 0
var _easy := false
var _state := "enter"
var _t := 0.0
var _round := 0
var _steps: Array = []
var _last_end := 0.0           # quando o ultimo golpe termina de passar pelo heroi
var _clock := 0.0
var _gap := 1.4
var _queue: Array = []         # desafios que faltam para machucar
var _flinch_t := 0.0           # levou um golpe da sequencia
var _flinch := 0
var _mimic_t := 0.0            # imita a seta mostrada
var _mimic := 0
var _hurt_t := 0.0
var _laugh_t := 0.0
var _fire_t := 0.0
var _lob_t := -1.0
var _lob_kind := ""
var _anim := 0.0
var _director
var _sprite: Sprite2D
var _code_art: Node2D
var _tex: Dictionary = {}


func setup() -> void:
	_sprite = Sprite2D.new()
	_sprite.centered = false
	add_child(_sprite)
	_code_art = ShapeS.new()
	_code_art.painter = func(c: CanvasItem) -> void: Art.boss(c, Bosses.FALLBACK[Bosses.idx(_cycle)])
	add_child(_code_art)
	visible = false


func _load_frames() -> void:
	_tex.clear()
	var id: String = Bosses.IDS[Bosses.idx(_cycle)]
	for f in Bosses.FRAMES:
		var path := "res://chefes/%s_%s.png" % [id, f]
		if ResourceLoader.exists(path):
			_tex[f] = load(path)


func _pose(pname: String) -> void:
	if _tex.has("idle0"):
		_code_art.visible = false
		_sprite.visible = true
		var t: Texture2D = _tex.get(pname, _tex["idle0"])
		_sprite.texture = t
		_sprite.offset = Vector2(-t.get_width() / 2.0, -t.get_height() + 4.0)
	else:
		_sprite.visible = false
		_code_art.visible = true


func start(cycle: int, director, easy: bool) -> void:
	_cycle = cycle
	_easy = easy
	_director = director
	_load_frames()
	_code_art.queue_redraw()
	max_hp = Bosses.hp_for(cycle)
	hp = max_hp
	_round = 0
	_queue.clear()
	_state = "enter"
	_t = 0.0
	_clock = 0.0
	_last_end = 0.0
	_hurt_t = 0.0
	_laugh_t = 0.0
	_flinch_t = 0.0
	_mimic_t = 0.0
	_fire_t = 0.0
	_lob_t = -1.0
	active = true
	visible = true
	rotation = 0.0
	scale = Vector2.ONE
	position = Vector2(1500.0, GROUND_Y)
	_director.hold = true
	_director.spawn_x = STAND_X + 110.0
	_pose("idle0")


func reset() -> void:
	if active and _director != null:
		_director.hold = false
		_director.spawn_x = _director.SPAWN_X
	active = false
	visible = false
	if challenge != null:
		challenge.stop()


## Golpes de uma rodada: padroes intercalados com os ataques proprios do chefao.
func _begin_round() -> void:
	var n := clampi(2 + _cycle + _round / 2, 2, 4) + (1 if hard else 0) if not _easy else 2
	_steps.clear()
	for i in n:
		_steps.append("pattern" if i % 2 == 0 else _special())
	if not _special_in():
		_steps.append(_special())
	_gap = maxf(1.15, (1.7 if _easy else 1.45) - 0.06 * float(_cycle) - 0.05 * float(_round))
	_last_end = _clock
	_state = "attack"
	_t = 0.0


func _special_in() -> bool:
	for s in _steps:
		if s != "pattern":
			return true
	return false


func _special() -> String:
	match Bosses.idx(_cycle) % 4:
		1:
			return ["lob", "breath"][randi() % 2]
		2:
			return ["lob", "quake"][randi() % 2]
		3:
			return ["lob", "breath", "quake"][randi() % 3]
	return "lob"


## Tempo ate o golpe alcancar o heroi, para nunca juntar dois golpes no mesmo pulo.
func _travel(step: String, sp: float) -> float:
	match step:
		"lob":
			return 0.35 + (STAND_X - 110.0 - HERO_X) / (sp + 150.0)
		"breath":
			return 0.35 + (STAND_X - 110.0 - HERO_X) / (sp + 120.0)
		"quake":
			return (1240.0 - HERO_X) / sp
	return (STAND_X + 110.0 - HERO_X) / sp


func _attack(sp: float) -> void:
	if _steps.is_empty():
		if _clock > _last_end + 0.7 and _lob_t < 0.0:
			_open_challenge()
		return
	var step: String = _steps[0]
	var arrive := _clock + _travel(step, sp)
	if arrive < _last_end + _gap * _director.air_k:
		return
	_steps.pop_front()
	_fire_t = 0.7
	_last_end = arrive
	match step:
		"pattern":
			_last_end += _director.spawn_now(_director.pick_pattern(EXCLUDE), sp) / sp
		"quake":
			_last_end += _director.quake(1240.0, sp) / sp
		_:
			_lob_t = 0.35
			_lob_kind = step


func _open_challenge() -> void:
	_state = "challenge"
	_t = 0.0
	if _queue.is_empty():
		_queue = [Bosses.challenge(_cycle)]
		if _queue[0] == "mix":
			_queue = [["ball", "buckets", "arrows"][(max_hp - hp) % 3]]
		if Bosses.idx(_cycle) >= 2 and hp == 1:
			_queue = ["ball", "buckets", "arrows"]
	challenge.start(_queue[0], _cycle, _easy, max_hp - hp, _director)


func _on_challenge_won() -> void:
	if not active:
		return
	if _state == "stunned":
		_state = "flee"
		_t = 0.0
		return
	_queue.pop_front()
	_hurt_t = 1.0
	if not _queue.is_empty():
		_state = "between"
		_t = 0.0
		return
	hp -= 1
	damaged.emit(hp)
	_round += 1
	_state = "hurt"
	_t = 0.0


func _on_challenge_lost() -> void:
	if not active:
		return
	if (Bosses.is_city(_cycle) or regen) and not _easy and hp > 0 and hp < max_hp:
		hp += 1   # nas cidades o chefao se recupera quando o heroi erra
		damaged.emit(hp)
	_laugh_t = 1.4
	missed.emit()
	_state = "hurt"
	_t = 0.0


## Mostra a seta com o corpo: 0 pula, 1 se abaixa.
func mimic(dir: int) -> void:
	_mimic = dir
	_mimic_t = 0.55


## Reage a um golpe da sequencia: 0 na cabeca, 1 nos pes, 2 voadora.
func flinch(dir: int) -> void:
	_flinch = dir
	_flinch_t = 0.6 if dir == 2 else 0.32


## So o desenho se mexe; a posicao da luta continua a mesma.
func _move_art(delta: float) -> void:
	_flinch_t = maxf(0.0, _flinch_t - delta)
	_mimic_t = maxf(0.0, _mimic_t - delta)
	var off := Vector2.ZERO
	var rot := 0.0
	var sc := Vector2.ONE
	if _mimic_t > 0.0:
		var u := sin(_mimic_t / 0.55 * PI)
		if _mimic == 0:
			off.y = -95.0 * u
			sc = Vector2(1.0 - 0.08 * u, 1.0 + 0.10 * u)
		else:
			sc = Vector2(1.0 + 0.16 * u, 1.0 - 0.36 * u)
	if _flinch_t > 0.0:
		var v := sin(_flinch_t / (0.6 if _flinch == 2 else 0.32) * PI)
		off += [Vector2(36, -8), Vector2(10, -46), Vector2(60, -60)][_flinch] * v
		rot = [0.22, -0.16, 0.5][_flinch] * v
	for n in [_sprite, _code_art]:
		n.position = off
		n.rotation = rot
		n.scale = sc
		n.modulate = Color(1.6, 1.5, 1.3) if _flinch_t > 0.0 and int(_flinch_t * 24.0) % 2 == 0 else Color.WHITE


func update(delta: float, sp: float) -> void:
	if not active:
		return
	sp = maxf(sp, 200.0)
	_t += delta
	_clock += delta
	_anim += delta
	if _lob_t >= 0.0:
		_lob_t -= delta
		if _lob_t < 0.0:
			var from := Vector2(position.x - 110.0, position.y - 170.0)
			if _lob_kind == "breath":
				_director.fireball(from.x)
			else:
				_director.lob(from + Vector2(0, 70), Bosses.projectile(_cycle))
	match _state:
		"enter":
			position.x = lerpf(1500.0, STAND_X, clampf(_t / 1.5, 0.0, 1.0))
			if _t >= 1.8:
				_begin_round()
		"attack":
			_attack(sp)
		"between":
			if _t >= 0.9:
				_open_challenge()
		"hurt":
			if _t >= 1.2:
				if hp <= 0:
					_state = "stunned"
					challenge.start("mash", _cycle, _easy, max_hp, _director)
				else:
					_begin_round()
		"flee":
			position.x += 560.0 * delta
			position.y -= 280.0 * delta
			rotation += 4.0 * delta
			if _t >= 1.4:
				active = false
				visible = false
				_director.hold = false
				_director.spawn_x = _director.SPAWN_X
				defeated.emit()
				return
	challenge.boss_pos = position + Vector2(0, -190)
	_hurt_t -= delta
	_laugh_t -= delta
	_fire_t -= delta
	# desenho e poses
	if _state != "flee":
		position.y = GROUND_Y + sin(_anim * 4.0) * 5.0
		if _laugh_t > 0.0:
			position.y -= absf(sin(_anim * 14.0)) * 26.0
		rotation = sin(_anim * 7.0) * 0.09 if _state == "stunned" else 0.0
	var cycle_idx: Array = [0, 1, 2, 1]
	var pose := "idle%d" % int(cycle_idx[int(_anim * 3.5) % 4])
	if _hurt_t > 0.0 or _flinch_t > 0.0 or _state == "stunned" or _state == "flee":
		pose = "hurt"
	elif _fire_t > 0.0:
		pose = "windup" if _fire_t > 0.35 else "throw"
	_pose(pose)
	_move_art(delta)
