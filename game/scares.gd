extends CanvasLayer
## Sustos da Mansao do Susto. Pequenos: porta rangendo e trovao que acende a casa.
## Grandes (tres por fase, em hora sorteada): a musica some, a lanterna falha e a criatura pula na tela.
## Durante o pulo o jogo fica parado, para ninguem perder vida por nao enxergar.
## Os clarões sao poucos e espacados (nunca mais de 3 por segundo).

const WARN := 1.5            # silencio e lanterna falhando antes do pulo
const JUMP := 0.95           # criatura na tela
const PICTURES := ["res://cenarios/susto_1.png", "res://cenarios/susto_2.png"]

var running := false
var auto_times: Array = []   # so para testes: horas fixas dos sustos
var _t := 0.0
var _times: Array = []
var _scare := -1.0           # tempo dentro do susto (-1 = nenhum)
var _n := 0
var _bolt := -1.0
var _next_bolt := 3.0
var _next_creak := 2.0
var _screamed := false
var _root: Node2D
var _back: ColorRect
var _pic: Sprite2D
var _art: Node2D


func setup() -> void:
	layer = 5
	_root = Node2D.new()
	add_child(_root)
	_back = ColorRect.new()
	_back.size = Vector2(1280, 720)
	_back.color = Color(0.03, 0.0, 0.05)
	_root.add_child(_back)
	_pic = Sprite2D.new()
	_root.add_child(_pic)
	_art = preload("res://shape.gd").new()
	_art.painter = _draw_creature
	_root.add_child(_art)
	_root.visible = false


func start(length: float) -> void:
	running = true
	_t = 0.0
	_n = 0
	_scare = -1.0
	_bolt = -1.0
	_next_bolt = randf_range(2.0, 4.0)
	_next_creak = randf_range(1.5, 4.0)
	_times = auto_times.duplicate() if not auto_times.is_empty() else [randf_range(0.18, 0.32) * length, randf_range(0.45, 0.60) * length, randf_range(0.74, 0.88) * length]
	_root.visible = false


func stop() -> void:
	running = false
	_root.visible = false


## Criatura na tela: o jogo espera.
func frozen() -> bool:
	return running and _scare >= WARN


## Devolve true no instante do pulo (a tela treme).
func update(delta: float, dark: Node2D) -> bool:
	if not running:
		return false
	if _scare >= 0.0:
		return _update_scare(delta, dark)
	_t += delta
	if not _times.is_empty() and _t >= float(_times[0]):
		_times.pop_front()
		_scare = 0.0
		_screamed = false
		Sound.hush(WARN + JUMP + 0.5)
		Sound.play("porta")
		return false
	_next_creak -= delta
	if _next_creak <= 0.0:
		_next_creak = randf_range(6.0, 10.0)
		Sound.play("porta")
	_next_bolt -= delta
	if _next_bolt <= 0.0:
		_next_bolt = randf_range(5.0, 9.0)
		_bolt = 0.0
		Sound.play("trovao")
	var lv := 1.0
	if _bolt >= 0.0:
		_bolt += delta
		lv = clampf(_bolt / 0.7, 0.12, 1.0)
		if _bolt > 0.7:
			_bolt = -1.0
	dark.set_level(lv)
	return false


func _update_scare(delta: float, dark: Node2D) -> bool:
	_scare += delta
	if _scare < WARN:
		# a lanterna falha duas vezes e apaga
		var off := (_scare > 0.35 and _scare < 0.55) or (_scare > 0.85 and _scare < 1.0) or _scare > 1.2
		dark.set_level(1.9 if off else 1.0)
		return false
	var k := (_scare - WARN) / JUMP
	if k >= 1.0:
		_scare = -1.0
		_n += 1
		_root.visible = false
		dark.set_level(1.0)
		_next_bolt = maxf(_next_bolt, 2.5)
		return false
	_root.visible = true
	var path: String = PICTURES[_n % PICTURES.size()]
	var has := ResourceLoader.exists(path)
	_pic.visible = has
	_art.visible = not has
	if has and _pic.texture == null or has and _pic.texture.resource_path != path:
		_pic.texture = load(path)
	var node: Node2D = _pic if has else _art
	var grow := 0.25 + 0.95 * minf(1.0, k / 0.16) + 0.25 * k   # vem de longe num pulo so
	var unit := 720.0 / _pic.texture.get_height() if has else 1.0
	node.scale = Vector2.ONE * grow * unit
	node.position = Vector2(640, 370) + Vector2(sin(_scare * 71.0), cos(_scare * 83.0)) * 14.0 * (1.0 - k)
	node.rotation = sin(_scare * 47.0) * 0.05
	if has and _n % 2 == 1:   # a segunda despenca do teto, de cabeca para baixo
		var fall := minf(1.0, k / 0.14)
		node.scale = Vector2.ONE * unit * (1.3 + 0.12 * k)
		node.position.y = lerpf(-520.0, 395.0, fall * fall) + cos(_scare * 83.0) * 12.0 * (1.0 - k)
	_root.modulate.a = clampf((1.0 - k) / 0.15, 0.0, 1.0)
	if not _screamed:
		_screamed = true
		Sound.play("grito")
		return true
	return false


## Enquanto nao ha imagem: so olhos e dentes brilhando no escuro.
func _draw_creature(c: CanvasItem) -> void:
	for s in [-1.0, 1.0]:
		var e := Vector2(170.0 * s, -110.0 - 22.0 * s)
		c.draw_circle(e, 104.0, Color(0.95, 0.75, 0.1, 0.25))
		c.draw_circle(e, 84.0, Color(1.0, 0.92, 0.45))
		c.draw_circle(e + Vector2(-8.0 * s, 8), 24.0, Color(0.12, 0.0, 0.08))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-330, 40), Vector2(0, 90), Vector2(330, 40), Vector2(230, 270), Vector2(0, 330), Vector2(-230, 270)]), Color(0.45, 0.03, 0.16))
	for i in 9:
		var x := -300.0 + 66.0 * float(i)
		var top := 90.0 - 50.0 * absf(x + 33.0) / 330.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, top - 8.0), Vector2(x + 64.0, top - 8.0), Vector2(x + 32.0, top + 92.0)]), Color(1.0, 0.97, 0.85))
		if i > 0 and i < 8:
			var by := 318.0 - 70.0 * absf(x + 33.0) / 260.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + 4.0, by), Vector2(x + 60.0, by), Vector2(x + 32.0, by - 84.0)]), Color(1.0, 0.97, 0.85))
