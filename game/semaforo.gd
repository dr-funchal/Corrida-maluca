extends Node
## Semaforo das cidades: o sinal aparece no caminho; no vermelho e preciso parar (segurar para baixo).
## O mundo fica parado ate o verde. Quem nao segurar perde uma vida (os menores so param sozinhos).

signal failed
signal say(line: String, text: String)
signal passed

const GROUND_Y := 596.0
const HERO_X := 270.0
const STOP_X := 520.0      # onde o sinal para na tela
const EVERY := 15.0

var k := 1.0               # quanto o mundo anda (0 = parado no vermelho)
var _st := ""
var _t := 0.0
var _cd := 9.0
var _ease := 1.0
var _missed := false
var _held := false
var _spr: Sprite2D
var _red: Texture2D
var _green: Texture2D
var _director


func setup(fx_root: Node2D, director) -> void:
	_director = director
	_red = load("res://cenarios/sinal_vermelho.png")
	_green = load("res://cenarios/sinal_verde.png")
	_spr = Sprite2D.new()
	_spr.visible = false
	fx_root.add_child(_spr)


func busy() -> bool:
	return _st != ""


func red() -> bool:
	return _st == "red"


func stop() -> void:
	if _st != "" and _director != null:
		_director.hold = false
	_st = ""
	_cd = 9.0
	k = 1.0
	if _spr != null:
		_spr.visible = false


## 'allow': pode comecar um sinal agora. 'ducking': o heroi esta parado, segurando para baixo.
func tick(delta: float, sp: float, ease: float, allow: bool, ducking: bool) -> void:
	_t += delta
	_ease = ease
	match _st:
		"":
			if not allow:
				return
			_cd -= delta
			if _cd <= 0.0:
				_st = "wait"
				_t = 0.0
				_director.hold = true
		"wait":   # os obstaculos que ja vinham passam primeiro
			var clear := true
			for o in _director.obstacles:
				if o.x > HERO_X - 110.0 and not o.dead:
					clear = false
			if clear or _t > 6.0:
				_st = "come"
				_spr.texture = _green
				_spr.position = Vector2(1360.0, GROUND_Y - _green.get_height() * 0.5 + 8.0)
				_spr.visible = true
		"come":
			_spr.position.x -= sp * delta
			if _spr.position.x <= STOP_X:
				_st = "red"
				_t = 0.0
				_missed = false
				_held = false
				k = 0.0
				_spr.texture = _red
				say.emit("hist_sinal", "Pare! Segure para baixo!")
		"red":
			var grace := 2.4 if _ease < 0.8 else (1.8 if _ease < 0.95 else 1.3)
			_held = _held or ducking
			if _t > grace and not ducking and not _missed:
				_missed = true
				if _ease >= 0.8:
					failed.emit()
			_spr.scale = Vector2.ONE * (1.0 + 0.06 * sin(_t * 9.0))
			if _t >= 3.2:
				_st = "go"
				_t = 0.0
				k = 1.0
				_spr.scale = Vector2.ONE
				_spr.texture = _green
				_director.hold = false
				say.emit("hist_sinal_verde", "Sinal verde! Corre!")
				if _held and not _missed:
					passed.emit()
		"go":
			_spr.position.x -= sp * delta
			if _spr.position.x < -200.0:
				_spr.visible = false
				_st = ""
				_cd = EVERY
