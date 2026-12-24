extends Node
## Movimentos novos: pulo duplo, planar, pisao e arrancada. Cada mundo ensina um (a galinha mostra) e ele
## fica para sempre. O nivel da pessoa diz quais ela usa: Facil so planar; Normal soma pulo duplo e pisao;
## Dificil os quatro.

const GROUND_Y := 596.0
const HERO_X := 270.0
const GLIDE_FALL := 170.0      # queda maxima com o paraquedas
const DASH_TIME := 0.38
const DASH_WAIT := 1.2
## movimento -> [mundo que ensina (0..), nivel minimo, nivel maximo que ensina]
const RULES := {"duplo": [0, 1], "planar": [1, 0], "pisao": [2, 1], "arranca": [3, 2]}
const LESSONS := [["duplo", "hist_aula_duplo", "Aperte de novo no ar!", "aula_duplo"],
	["planar", "hist_aula_planar", "Segure para planar!", "aula_planar"],
	["pisao", "hist_aula_pisao", "No ar, aperte para baixo!", "aula_pisao"],
	["arranca", "hist_aula_arranca", "Aperte para o lado!", "aula_arranca"]]

var level := 2                 # 0 facil, 1 normal, 2 dificil
var world := 0                 # maior mundo que a pessoa ja alcancou
var air_used := false
var spin_t := 0.0              # bolinha do pulo duplo
var gliding := false
var pounding := false
var dash_t := 0.0
var dash_cd := 0.0

var _fx: Node2D
var _bits: Array = []          # [sprite, vida, vida total, anda com o chao, cresce]
var _hen: Sprite2D
var _hen_t := 0.0


func setup(fx_root: Node2D) -> void:
	_fx = fx_root
	_hen = Sprite2D.new()
	_hen.visible = false
	_fx.add_child(_hen)


func has(move: String) -> bool:
	return world >= RULES[move][0] and level >= RULES[move][1]


func moves() -> Array:
	var out: Array = []
	for m in RULES:
		if has(m):
			out.append(m)
	return out


## Aula do mundo 'w', ou [] se nao ha novidade para este nivel.
func lesson(w: int) -> Array:
	if w < 0 or w >= LESSONS.size() or level < RULES[LESSONS[w][0]][1]:
		return []
	return LESSONS[w]


func reset() -> void:
	landed()
	dash_cd = 0.0
	for b in _bits:
		(b[0] as Sprite2D).queue_free()
	_bits.clear()
	_hen.visible = false
	_hen_t = 0.0


## Tocou o chao (ou a corrida mudou de modo).
func landed() -> void:
	air_used = false
	pounding = false
	gliding = false
	spin_t = 0.0
	dash_t = 0.0


func dashing() -> bool:
	return dash_t > 0.0


## Quanto o heroi avanca na tela durante a arrancada.
func dash_dx() -> float:
	return 190.0 * sin(PI * (1.0 - dash_t / DASH_TIME)) if dash_t > 0.0 else 0.0


func start_dash() -> void:
	dash_t = DASH_TIME
	dash_cd = DASH_WAIT
	pounding = false


func show_hen(pic: String) -> void:
	_hen.texture = load("res://cenarios/%s.png" % pic)
	_hen.visible = true
	_hen_t = 0.0


## Figura solta (nuvem, impacto, rastro, pedacos quebrados) que some sozinha.
func bit(pic: String, pos: Vector2, life: float, scroll: bool, grow: float = 0.0, scale: float = 1.0) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/%s.png" % pic)
	s.position = pos
	s.scale = Vector2.ONE * scale
	_fx.add_child(s)
	_bits.append([s, life, life, scroll, grow])


func tick(delta: float, sp: float, t: float) -> void:
	dash_cd -= delta
	spin_t -= delta
	dash_t = maxf(0.0, dash_t - delta)
	for i in range(_bits.size() - 1, -1, -1):
		var b: Array = _bits[i]
		var s: Sprite2D = b[0]
		b[1] -= delta
		if b[1] <= 0.0:
			s.queue_free()
			_bits.remove_at(i)
			continue
		if b[3]:
			s.position.x -= sp * delta
		s.scale += Vector2.ONE * float(b[4]) * delta
		s.modulate.a = minf(1.0, float(b[1]) / float(b[2]) * 1.8)
	if _hen.visible:
		_hen_t += delta
		var x := lerpf(1420.0, 930.0, smoothstep(0.0, 0.7, _hen_t))
		if _hen_t > 3.2:
			x = lerpf(930.0, -200.0, (_hen_t - 3.2) / 1.1)
		_hen.position = Vector2(x, 300.0 + sin(t * 5.0) * 24.0)
		_hen.rotation = sin(t * 7.0) * 0.08
		if _hen_t > 4.3:
			_hen.visible = false
