extends Node
## Historias dos modos: nada comeca do nada. O foguete ou o veiculo aparece no caminho e o heroi sobe nele;
## o gigante esta dormindo, acorda quando o heroi passa e so entao persegue. Na volta, o heroi desce.
## O main chama tick() e, quando go() e emitido, liga o modo.

signal go(kind: String)
signal say(line: String, text: String)

const ShapeS = preload("res://shape.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const Descida = preload("res://game/descida.gd")
const Fuga = preload("res://game/fuga.gd")

const GROUND_Y := 596.0
const HERO_X := 270.0
const THIEF_LINES := {"papagaio": "Ei! O papagaio pegou as maçãs!", "peixe": "Ei! O peixe pegou as maçãs!", "filhote": "Ei! O dinossaurinho pegou as maçãs!",
	"macaco": "Ei! O macaco pegou as maçãs!", "raposa": "Ei! A raposa pegou as maçãs!", "pinguim": "Ei! O pinguim pegou as maçãs!", "pandav": "Ei! O panda pegou as maçãs!",
	"guaxinim": "O guaxinim! Ele está com o cartão-postal!"}
const CANNON_LINES := {"canhao_bolas": "Um canhão de bolinhas! Acerte os alvos!", "canhao_agua": "Um canhão de água! Apague as tochas!"}
const WAKE_X := -60.0      # onde o gigante acorda: o mesmo ponto em que a perseguicao o desenha
const CAM := 190.0

## tema da descida -> [frase na tela, fala]
const RIDE_LINES := {"deserto": "Um carrinho! Vamos descer as dunas!", "neve": "Um trenó! Vamos descer a montanha!",
	"rio": "Uma boia! Vamos descer o rio!", "china": "O barco do dragão! Vamos navegar!", "ceu": "Uma nuvem! Vamos escorregar no arco-íris!",
	"restaurante": "Uma bandeja! Vamos descer na calda!", "espaco": "Um disco voador! Vamos voar para baixo!",
	"pirata": "Um barco! Vamos descer a cachoeira!", "mar": "Uma tartaruga! Vamos nadar com ela!", "mina": "Um carrinho! Vamos entrar na caverna!",
	"metro": "O metrô! Vamos entrar na estação!", "patinete": "Um patinete! Vamos descer a avenida!",
	"rolima": "Um carrinho de rolimã! Vamos descer a ladeira!", "sena": "Um barquinho! Vamos passear no rio Sena!",
	"lambreta": "Uma lambreta! Vamos passear por Roma!"}
const SLEEP_LINES := {"robo": "Psiu! O robô gigante está dormindo...", "dragao": "Psiu! O dragão está dormindo...",
	"golem": "Psiu! O gigante de pedra está dormindo...", "fera": "Psiu! A fera está dormindo...",
	"bola": "Olha! Uma bola de neve gigante...", "mansao": "Psiu! O monstro da mansão está dormindo...", "tv": "Psiu! O rei da televisão está dormindo...", "rex": "Psiu! O tiranossauro está dormindo...",
	"transito": "Psiu! O robô do trânsito está dormindo...", "gladiador": "Psiu! O gladiador de pedra está dormindo..."}

var cam := 0.0
var hero_y := 0.0
var hero_dx := 0.0
var _kind := ""
var _what := ""
var _st := ""
var _t := 0.0
var _x := 0.0
var _prop: Sprite2D
var _arrow: ShapeS
var _zz: Label
var _obs_root: Node2D
var _fx_root: Node2D
var _director


func setup(obs_root: Node2D, fx_root: Node2D, director) -> void:
	_obs_root = obs_root
	_fx_root = fx_root
	_director = director
	_prop = Sprite2D.new()
	_prop.visible = false
	obs_root.add_child(_prop)
	_arrow = ShapeS.new()
	_arrow.painter = func(c: CanvasItem) -> void:
		var p := PackedVector2Array([Vector2(-34, -40), Vector2(34, -40), Vector2(0, 8)])
		c.draw_colored_polygon(p, Color(1.0, 0.82, 0.15))
		c.draw_polyline(PackedVector2Array([p[0], p[1], p[2], p[0]]), Color(0.25, 0.12, 0.35), 7.0, true)
	_arrow.visible = false
	fx_root.add_child(_arrow)
	_zz = UiKit.label("", 64, Color.WHITE, Vector2.ZERO, Vector2(200, 80))
	_zz.visible = false
	fx_root.add_child(_zz)


func busy() -> bool:
	return _st != ""


## O heroi esta sendo levado pela historia (nao obedece aos botoes)?
func holds_hero() -> bool:
	return _st in ["hop", "drive", "out"]


func stop() -> void:
	_st = ""
	cam = 0.0
	hero_y = 0.0
	hero_dx = 0.0
	if _prop != null:
		_prop.visible = false
		_arrow.visible = false
		_zz.visible = false


## kind: "voo", "descida", "fuga", "ladrao" ou "canhao". what: tema, monstro, ladrao ou canhao.
func arrive(kind: String, what: String = "") -> void:
	stop()
	_kind = kind
	_what = what
	_st = "wait"
	_t = 0.0


## Fim de uma descida: o heroi desce do veiculo, que fica para tras.
func leave(theme: String) -> void:
	stop()
	_kind = "descida"
	_what = theme
	_vehicle()
	_x = HERO_X
	_st = "out"
	_t = 0.0
	hero_y = -_seat()
	say.emit("hist_chegou", "Chegamos! Vamos correr!")
	_place()


func tick(delta: float, sp: float) -> void:
	if _st == "":
		cam = move_toward(cam, 0.0, delta * 260.0)
		return
	_t += delta
	match _st:
		"wait":   # espera os obstaculos passarem
			var clear := true
			for o in _director.obstacles:
				if o.x > HERO_X - 110.0 and not o.dead:
					clear = false
			if clear or _t > 6.0:
				_appear()
			if _st != "come":   # ainda nao ha nada para desenhar
				return
		"come":
			_x -= sp * delta
			if _kind == "fuga":
				if _x <= WAKE_X:
					_x = WAKE_X
					_st = "wake"
					_t = 0.0
					_zz.text = "!"
					_zz.add_theme_color_override("font_color", Color(1.0, 0.4, 0.25))
					_prop.modulate = Color(1.75, 1.6, 1.75) if _what == "mansao" else Color.WHITE
					say.emit("hist_acordou", "Acordou! Corre!")
			elif _x <= HERO_X + (6.0 if _kind == "voo" else (105.0 if _kind == "canhao" else 60.0)):
				if _kind == "voo" or _kind == "canhao":
					_finish()
					return
				_st = "hop"
				_t = 0.0
		"wake":
			cam = move_toward(cam, CAM, delta * 260.0)
			if _t >= 1.1:
				_finish()
				return
		"hop":   # pula para dentro do veiculo
			var u := minf(_t / 0.6, 1.0)
			_x = move_toward(_x, HERO_X, 300.0 * delta)
			hero_y = lerpf(0.0, -_seat(), u) - sin(u * PI) * 130.0
			if u >= 1.0:
				_st = "drive"
				_t = 0.0
		"drive":
			hero_dx += 1100.0 * _t * delta
			_x = HERO_X + hero_dx
			hero_y = -_seat() - absf(sin(_t * 14.0)) * 6.0
			if _t >= 1.0:
				_finish()
				return
		"out":
			var v := clampf((_t - 0.5) / 0.6, 0.0, 1.0)
			hero_y = lerpf(-_seat(), 0.0, v) - sin(v * PI) * 110.0
			if _t > 0.5:
				_x -= sp * delta
			if v >= 1.0:
				hero_y = 0.0
				_st = "gone"
		"gone":
			_x -= sp * delta
			if _x < -400.0:
				stop()
				return
	_place()


func _finish() -> void:
	var k := _kind
	var keep := cam
	stop()
	cam = keep
	go.emit(k)


func _appear() -> void:
	if _kind == "ladrao":   # o proprio ladrao passa correndo (game/ladrao.gd)
		say.emit("hist_ladrao_" + _what, THIEF_LINES[_what])
		_finish()
		return
	_st = "come"
	_t = 0.0
	_x = 1500.0
	match _kind:
		"canhao":
			_prop.texture = load("res://cenarios/%s.png" % _what)
			_prop.scale = Vector2.ONE
			_prop.modulate = Color.WHITE
			_parent(_obs_root)
			say.emit("hist_" + _what, CANNON_LINES[_what])
		"voo":
			_prop.texture = load("res://cenarios/foguete.png")
			_prop.scale = Vector2(0.95, 0.95)
			_parent(_obs_root)
			say.emit("hist_foguete", "Um foguete! Vamos voar!")
		"descida":
			_vehicle()
			say.emit("hist_desce_" + _what, RIDE_LINES[_what])
		"fuga":
			_prop.texture = load("res://cenarios/m_%s_%d.png" % [_what, 3 if _what == "rex" else 0])   # o rex tem um quadro de olhos fechados
			var k: float = Fuga.HEIGHT[_what] / float(_prop.texture.get_height())
			_prop.scale = Vector2(k, k)
			_prop.modulate = Color(0.72, 0.72, 0.9)
			_parent(_obs_root)
			_zz.text = "" if _what == "bola" else "Z z z"
			_zz.add_theme_color_override("font_color", Color.WHITE)
			_zz.visible = true
			say.emit("hist_dorme_" + _what, SLEEP_LINES[_what])
	_prop.visible = true


func _vehicle() -> void:
	var ride: String = Descida.THEMES[_what]["ride"]
	_prop.texture = load("res://cenarios/%s.png" % ride)
	var ts := _prop.texture.get_size()
	var k := minf(250.0 / ts.x, 145.0 / ts.y)
	_prop.scale = Vector2(k, k)
	_prop.modulate = Color.WHITE
	_parent(_fx_root)   # na frente do heroi: ele fica sentado dentro
	_prop.visible = true


func _parent(root: Node2D) -> void:
	if _prop.get_parent() != root:
		_prop.reparent(root, false)


func _seat() -> float:
	return minf(_prop.texture.get_height() * _prop.scale.y * 0.45, 62.0)


func _place() -> void:
	var h := _prop.texture.get_height() * absf(_prop.scale.y)
	var y := GROUND_Y + 14.0 - h * 0.5
	if _kind == "fuga":
		var breathe := 1.0 + 0.025 * sin(_t * 3.0) if _st == "come" else 1.0
		var shake := sin(_t * 40.0) * 8.0 if _st == "wake" else 0.0
		_prop.position = Vector2(_x + shake, y - (breathe - 1.0) * h * 0.5)
		_prop.scale.y = _prop.scale.x * breathe
		_zz.position = Vector2(_x - 40.0, GROUND_Y - h - 60.0 + sin(_t * 2.5) * 10.0)
		_zz.visible = true
		_arrow.visible = false
		return
	_prop.position = Vector2(_x, y)
	_arrow.visible = _st == "come"
	_arrow.position = Vector2(_x, GROUND_Y - h - 50.0 - absf(sin(_t * 6.0)) * 26.0)
