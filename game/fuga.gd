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
## altura de cada monstro na tela (cenarios/m_<id>_<0..3>.png, de tools/recortar_monstros.gd)
const HEIGHT := {"robo": 340.0, "dragao": 310.0, "golem": 355.0, "fera": 355.0, "bola": 330.0, "mansao": 340.0, "tv": 350.0, "rex": 320.0,
	"estatua": 345.0, "transito": 345.0, "caranguejo": 290.0, "gargula": 320.0, "gladiador": 340.0}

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
var _kind := ""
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


## kind: qual monstro (chave de HEIGHT). Cada um tem 4 quadros correndo para a direita.
func start(length: float, ease: float, hard: float, kind: String) -> void:
	active = true
	chasing = true
	_len = length
	_ease = ease
	_hard = hard
	_kind = kind
	_frames.clear()
	for k in 4:
		_frames.append(load("res://cenarios/m_%s_%d.png" % [kind, k]))
	_big.texture = _frames[0]
	_size = HEIGHT[kind] / float(_frames[0].get_height())
	_big.modulate = Color(1.75, 1.6, 1.75) if kind == "mansao" else Color.WHITE   # roxo no escuro: precisa de brilho
	_big.visible = true
	_big.rotation = 0.0
	_st = "run"
	_t = 0.0
	_step = 0.0
	dist = 1.15
	_drop = 0.0
	_squash = 0.0
	_passed.clear()
	_gate.visible = false
	_bars.visible = false
	_director.rush = true
	Sound.play("trovao" if kind == "bola" else "grito")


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
	var x := lerpf(HERO_X - 110.0, -170.0, clampf(dist, 0.0, 1.5))
	if not chasing:
		x = minf(x, _gate_x - 150.0)
	# um ciclo de 4 quadros = duas passadas (o monstro sobe nos quadros 1 e 3)
	_big.texture = _frames[int(_step / (PI * 0.5)) % 4]
	var near := clampf(1.0 - dist, 0.0, 1.0)
	var k := _size * (1.0 + 0.10 * near)
	var h := float(_big.texture.get_height()) * k
	var lift := absf(sin(_step)) * 14.0
	var lean := 0.04 * near * (1.0 if chasing else -1.5)
	if _kind == "mansao":   # nao tem pernas: flutua
		lift = 34.0 + sin(_step * 0.5) * 16.0
	elif _kind == "bola":   # o rosto fica em pe; a bola so quica
		lift = absf(sin(_step)) * 18.0
		lean = sin(_step * 0.5) * 0.05
	_big.rotation = lean
	_big.scale = Vector2(k * (1.0 - 0.35 * _squash), k * (1.0 + 0.12 * _squash))
	_big.position = Vector2(x, GROUND_Y + 14.0 - h * 0.5 - lift)
	if chasing and _kind != "mansao" and int(_step / PI) != int((_step - delta * (5.0 + sp / 160.0)) / PI):
		Sound.play("land")
	_gate.position = Vector2(_gate_x, GROUND_Y + 16.0 - float(_gate.texture.get_height()) * GATE * 0.5)
	_bars.position = Vector2(_gate_x, GROUND_Y + 12.0 - 126.0 - (1.0 - _drop * _drop) * 250.0)
	_bars.modulate.a = 1.0 if _drop > 0.0 else 0.0
