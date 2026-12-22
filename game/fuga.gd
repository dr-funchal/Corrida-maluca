extends Node
## Fuga do gigante: algo enorme corre atras do heroi. Passar pelos desafios afasta o monstro, tropecar o aproxima.
## No fim, o portao do castelo fecha bem na cara dele. O main chama tick() e stumble().

signal caught
signal ended

const GROUND_Y := 596.0
const HERO_X := 270.0
const FAR := 0.62           # vantagem maxima
const GATE := 1.12          # tamanho do arco
const CAM := 190.0          # a camera recua para o monstro caber na tela

var active := false
var dist := 1.0             # 1 longe .. 0 pegou
var cam := 0.0
var chasing := false        # verdadeiro ate o portao fechar
var _t := 0.0
var _len := 18.0
var _hard := 1.0
var _ease := 1.0
var _st := ""
var _gate_x := 0.0
var _drop := 0.0
var _passed: Dictionary = {}
var _director
var _big: Sprite2D
var _gate: Sprite2D
var _bars: Sprite2D
var _frames: Array = []
var _rolls := false
var _step := 0.0
var _squash := 0.0
var _size := 1.0


func setup(obs_root: Node2D, fx_root: Node2D, director) -> void:
	_director = director
	# de tras para a frente: monstro, grade, arco (o heroi passa na frente de tudo)
	_big = Sprite2D.new()
	_big.visible = false
	obs_root.add_child(_big)
	_bars = Sprite2D.new()
	_bars.texture = load("res://cenarios/grade.png")
	_bars.scale = Vector2(1.02, 1.45)
	_bars.visible = false
	obs_root.add_child(_bars)
	_gate = Sprite2D.new()
	_gate.texture = load("res://cenarios/portao.png")
	_gate.scale = Vector2(GATE, GATE)
	_gate.visible = false
	obs_root.add_child(_gate)


## frames: imagens do monstro (olhando para a esquerda se 'flip'); rolls: rola em vez de correr.
func start(length: float, ease: float, hard: float, frames: Array, flip: bool, rolls: bool) -> void:
	active = true
	chasing = true
	_len = length
	_ease = ease
	_hard = hard
	_frames = frames
	_rolls = rolls
	_big.texture = frames[0]
	_big.flip_h = flip
	_size = 350.0 / float(frames[0].get_height())
	_big.modulate = Color.WHITE
	_big.visible = true
	_big.rotation = 0.0
	_st = "run"
	_t = 0.0
	dist = 1.15
	_drop = 0.0
	_squash = 0.0
	_passed.clear()
	_gate.visible = false
	_bars.visible = false
	_director.rush = true
	Sound.play("grito" if not rolls else "trovao")


func stop() -> void:
	active = false
	chasing = false
	cam = 0.0
	if _big != null:
		_big.visible = false
		_gate.visible = false
		_bars.visible = false


func stumble() -> void:
	dist -= 0.24 if _ease >= 0.8 else 0.15


func tick(delta: float, sp: float) -> void:
	if not active:
		return
	_t += delta
	cam = move_toward(cam, CAM if chasing else 0.0, delta * 260.0)
	if chasing:
		_chase(delta, sp)
	else:   # o portao fechou: o monstro fica para tras junto com ele
		_gate_x -= sp * delta
		_drop = move_toward(_drop, 1.0, delta * 7.0)
		if _drop >= 1.0 and _st == "slam":
			_st = "bye"
			_squash = 1.0
			Sound.play("trovao")
			ended.emit()
		if _gate_x < -520.0:
			stop()
			return
	_draw_all(delta, sp)


func _chase(delta: float, sp: float) -> void:
	if dist > FAR:   # chega correndo e fica sempre a vista
		dist = move_toward(dist, FAR, delta * 0.4)
	dist -= delta * (0.030 if _ease >= 0.8 else 0.018) * _hard
	for o in _director.obstacles:   # cada desafio vencido abre vantagem
		if not o.dead and o.zone == "" and o.x < HERO_X - 70.0 and not _passed.has(o):
			_passed[o] = true
			dist = maxf(dist, minf(dist + 0.05, FAR))
	if dist <= 0.0:
		dist = FAR + 0.15
		caught.emit()
	if _st == "run" and _t > _len:
		_st = "gate"
		_director.hold = true
		_gate_x = 1560.0
		for o in _director.obstacles:
			_gate_x = maxf(_gate_x, o.x + o.hw + sp * 0.9)
		_gate.visible = true
		_bars.visible = true
	if _st == "gate":
		_gate_x -= sp * delta
		if _gate_x < HERO_X - 20.0:
			_st = "slam"
			chasing = false
			_director.hold = false
			_director.rush = false
			dist = maxf(dist, 0.35)


func _draw_all(delta: float, sp: float) -> void:
	_step += delta * (5.0 + sp / 160.0)
	_squash = move_toward(_squash, 0.0, delta * 1.2)
	var hop := absf(sin(_step))
	var x := lerpf(HERO_X - 170.0, -230.0, clampf(dist, 0.0, 1.5))
	if not chasing:
		x = minf(x, _gate_x - 150.0)
	if _frames.size() > 1:
		_big.texture = _frames[int(_step * 0.8) % _frames.size()]
	var near := clampf(1.0 - dist, 0.0, 1.0)
	var k := _size * (1.0 + 0.10 * near)
	var h := float(_big.texture.get_height()) * k
	if _rolls:
		_big.rotation += sp / 190.0 * delta if chasing else 0.0
		_big.scale = Vector2(k, k)
		_big.position = Vector2(x, GROUND_Y + 10.0 - h * 0.5 - hop * 8.0)
	else:
		_big.rotation = (0.06 + 0.10 * near) * (1.0 if chasing else -0.6) + sin(_step) * 0.05
		_big.scale = Vector2(k * (1.0 - 0.35 * _squash), k * (1.0 + 0.04 * hop + 0.12 * _squash))
		_big.position = Vector2(x, GROUND_Y + 14.0 - h * 0.5 - hop * 26.0)
	if chasing and int(_step / PI) != int((_step - delta * (5.0 + sp / 160.0)) / PI):
		Sound.play("land")
	_gate.position = Vector2(_gate_x, GROUND_Y + 16.0 - float(_gate.texture.get_height()) * GATE * 0.5)
	_bars.position = Vector2(_gate_x, GROUND_Y + 12.0 - 126.0 - (1.0 - _drop * _drop) * 250.0)
	_bars.modulate.a = 1.0 if _drop > 0.0 else 0.0
