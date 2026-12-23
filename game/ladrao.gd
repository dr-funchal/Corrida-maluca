extends Node
## Pega o ladrao: um bichinho leva um saco de macas e corre na frente. Cada desafio vencido aproxima;
## cada tropeco afasta. Alcancou: as macas voltam. O tempo acabou: ele escapa (o main cobra uma vida).

signal ended(got: bool)

const GROUND_Y := 596.0
const HERO_X := 270.0
const NEAR_X := 460.0     # colado no heroi
const FAR_X := 1150.0
## altura de cada ladrao (cenarios/l_<id>_<0..3>.png, virados para a direita)
const HEIGHT := {"papagaio": 135.0, "peixe": 130.0, "filhote": 145.0, "macaco": 150.0, "raposa": 140.0, "pinguim": 140.0, "pandav": 140.0, "guaxinim": 145.0}

var active := false
var dist := 0.75          # 1 longe .. 0 pegou
var _t := 0.0
var _len := 22.0
var _ease := 1.0
var _hard := 1.0
var _st := ""
var _x := -150.0
var _hop := 0.0
var _drop := 1.0
var _passed: Dictionary = {}
var _frames: Array = []
var _spr: Sprite2D
var _director


func setup(obs_root: Node2D, director) -> void:
	_director = director
	_spr = Sprite2D.new()
	_spr.visible = false
	obs_root.add_child(_spr)


func start(length: float, ease: float, hard: float, kind: String) -> void:
	active = true
	_len = length
	_ease = ease
	_hard = hard
	_frames.clear()
	for k in 4:
		_frames.append(load("res://cenarios/l_%s_%d.png" % [kind, k]))
	_spr.texture = _frames[0]
	var s: float = HEIGHT[kind] / float(_frames[0].get_height())
	_spr.scale = Vector2(s, s)
	_spr.rotation = 0.0
	_spr.visible = true
	dist = 0.75
	_t = 0.0
	_x = -150.0
	_hop = 0.0
	_drop = 1.0
	_st = "in"
	_passed.clear()
	_director.hold = true
	_place(0.0)


func stop() -> void:
	active = false
	_st = ""
	if _spr != null:
		_spr.visible = false


func stumble() -> void:
	if _st == "run":
		dist = minf(dist + (0.18 if _ease >= 0.8 else 0.10), 1.0)


func _goal_x() -> float:
	return lerpf(NEAR_X, FAR_X, clampf(dist, 0.0, 1.0))


func tick(delta: float, sp: float) -> void:
	if not active:
		return
	_t += delta
	var lift := 0.0
	match _st:
		"in":   # passa correndo pelo heroi com o saco
			_x += 950.0 * delta
			if _x >= _goal_x():
				_x = _goal_x()
				_st = "run"
				_t = 0.0
				_director.hold = false
				_director.rush = true
		"run":
			dist -= delta * (0.008 if _ease >= 0.8 else 0.022) / _hard
			for o in _director.obstacles:
				if not o.dead and o.zone == "" and o.x < HERO_X - 70.0 and not _passed.has(o):
					_passed[o] = true
					dist -= 0.085 if _ease >= 0.8 else 0.13
			_x = move_toward(_x, _goal_x(), 340.0 * delta)
			var near := false
			for o in _director.obstacles:   # ele pula os obstaculos tambem
				if not o.dead and o.zone == "" and not o.fly and absf(o.x - _x) < 150.0:
					near = true
			_hop = move_toward(_hop, 130.0 if near else 0.0, 700.0 * delta)
			lift = _hop
			_drop -= delta
			if _drop <= 0.0:   # deixa cair macas pelo caminho
				_drop = 1.3
				_director._spawn_item(0, _x - 40.0, GROUND_Y - 60.0)
			if dist <= 0.0:
				_finish("got")
			elif _t > _len:
				_finish("gone")
		"got":   # tropeca e sai rodopiando
			_x += 260.0 * delta
			lift = 420.0 * _t - 520.0 * _t * _t + _hop
			_spr.rotation += 14.0 * delta
			if _t > 1.0:
				stop()
				return
		"gone":
			_x += 800.0 * delta
			if _x > 1500.0:
				stop()
				return
	_place(lift)


func _finish(how: String) -> void:
	_st = how
	_t = 0.0
	_director.rush = false
	ended.emit(how == "got")


func _place(lift: float) -> void:
	_spr.texture = _frames[int(_t * 11.0) % 4]
	var h := _spr.texture.get_height() * _spr.scale.y
	_spr.position = Vector2(_x, GROUND_Y + 12.0 - h * 0.5 - lift - absf(sin(_t * 17.0)) * 7.0)
