extends Node2D
## Mapa da aventura: 20 fases em 4 mundos, com o castelo do chefao no fim de cada um.
## Os 3 primeiros mundos ficam na ilustracao mapa/fundo.png; o 4o tem uma pagina propria, com ilhas no ceu.
## Modo "escolher" (antes de correr): esquerda/direita trocam entre os mundos ja abertos.
## Modo "viajar" (entre fases): o heroi pula ate a proxima fase e a corrida continua sozinha.

signal go(phase: int)
signal closed

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const Biomes = preload("res://data/biomes.gd")
const Bosses = preload("res://data/bosses.gd")
const Worlds = preload("res://data/worlds.gd")

const W := 1280.0
const TRAVEL := 1.3
const TRAVEL_WORLD := 2.4      # troca de mundo: a estrada da a volta

const BG = preload("res://mapa/fundo.png")
const ISLANDS = preload("res://mapa/ilhas.png")   # segunda pagina (tools/cenarios3d/mapa.js)
const COIN_LOCKED = preload("res://mapa/bloqueada.png")
const COIN_OPEN = preload("res://mapa/atual.png")
const COIN_DONE = preload("res://mapa/concluida.png")
const STAR_ON = preload("res://mapa/estrela.png")
const STAR_OFF = preload("res://mapa/estrela_apagada.png")
const COIN := 0.5              # escala dos medalhoes

const NODES: Array[Vector2] = [
	Vector2(234, 590), Vector2(373, 590), Vector2(509, 588), Vector2(648, 590), Vector2(794, 590),
	Vector2(1005, 394), Vector2(864, 400), Vector2(723, 405), Vector2(581, 406), Vector2(439, 404),
	Vector2(284, 243), Vector2(430, 238), Vector2(571, 248), Vector2(710, 248), Vector2(841, 243),
	Vector2(150, 520), Vector2(385, 400), Vector2(625, 520), Vector2(850, 400), Vector2(1090, 520),
]
const BENDS := [
	[Vector2(930, 592), Vector2(1040, 560), Vector2(1125, 500), Vector2(1185, 440), Vector2(1130, 392)],
	[Vector2(310, 398), Vector2(175, 365), Vector2(100, 310), Vector2(135, 262), Vector2(200, 246)],
]
const PAGE_2 := 15             # primeira fase da segunda pagina
const BOSS_SIZE := [0.36, 0.30, 0.38, 0.40]
const BOSS_FEET := [Vector2(1100, 625), Vector2(325, 415), Vector2(1065, 300), Vector2(1196, 512)]

var travelling := false
var _dyn: Node2D
var _page1: Node2D
var _page2: Node2D
var _hero: Dictionary = {}
var _title: Label
var _hint: Label
var _player := 0
var _open_worlds := 1
var _world := 0
var _from := 0
var _to := 0
var _t := 0.0
var _coins: Array[Sprite2D] = []
var _path := PackedVector2Array()


func setup() -> void:
	var bg := Sprite2D.new()
	bg.texture = BG
	bg.centered = false
	add_child(bg)
	_page1 = bg
	_page2 = ShapeS.new()
	_page2.painter = _paint_page2
	add_child(_page2)
	_dyn = Node2D.new()
	add_child(_dyn)
	_title = UiKit.label("", 50, Color(1, 0.88, 0.35), Vector2(0, 8), Vector2(W, 66))
	_title.add_theme_constant_override("outline_size", 16)
	add_child(_title)
	_hint = UiKit.label("", 28, Color.WHITE, Vector2(0, 672), Vector2(W, 40))
	_hint.add_theme_constant_override("outline_size", 12)
	add_child(_hint)
	visible = false


## Posicao da fase: centro de cada plataforma pintada em mapa/fundo.png.
static func node_pos(phase: int) -> Vector2:
	return NODES[phase]


## Caminho entre duas fases. Na troca de mundo, segue a curva da estrada.
static func _route(from: int, to: int) -> PackedVector2Array:
	var pts := PackedVector2Array([NODES[from]])
	if from < PAGE_2 and to >= PAGE_2:   # chega voando pela esquerda da outra pagina
		return PackedVector2Array([Vector2(-80, 330), NODES[to]])
	if to == from + 1 and to % Worlds.PER_WORLD == 0:
		pts.append_array(BENDS[from / Worlds.PER_WORLD])
	if to != from:
		pts.append(NODES[to])
	return pts


## Segunda pagina: ceu do entardecer, ilhas flutuantes dos 5 temas e o castelo da Fera.
static func _paint_page2(c: CanvasItem) -> void:
	c.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W, 0), Vector2(W, 400), Vector2(0, 400)]),
		PackedColorArray([Color("1d1a5e"), Color("1d1a5e"), Color("b765c4"), Color("b765c4")]))
	c.draw_polygon(PackedVector2Array([Vector2(0, 400), Vector2(W, 400), Vector2(W, 720), Vector2(0, 720)]),
		PackedColorArray([Color("b765c4"), Color("b765c4"), Color("ffb27a"), Color("ffb27a")]))
	Art.stars(c)
	c.draw_texture(ISLANDS, Vector2.ZERO)


## Ponto a uma fracao k (0 a 1) do comprimento do caminho.
static func _along(pts: PackedVector2Array, k: float) -> Vector2:
	var total := 0.0
	for i in pts.size() - 1:
		total += pts[i].distance_to(pts[i + 1])
	var left := total * k
	for i in pts.size() - 1:
		var d := pts[i].distance_to(pts[i + 1])
		if left <= d and d > 0.0:
			return pts[i].lerp(pts[i + 1], left / d)
		left -= d
	return pts[pts.size() - 1]


func _sprite(tex: Texture2D, pos: Vector2, sc: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = pos
	s.scale = Vector2(sc, sc)
	_dyn.add_child(s)
	return s


func _fill(reached: int) -> void:
	for ch in _dyn.get_children():
		ch.queue_free()
	_coins.clear()
	var second := reached >= PAGE_2
	_page1.visible = not second
	_page2.visible = second
	for w in Worlds.COUNT:
		if (w == Worlds.COUNT - 1) != second:
			continue
		# chefao vencido aparece tonto e apagadinho
		var beaten := Save.phase_stars(_player, (w + 1) * Worlds.PER_WORLD - 1) & 1 != 0
		var path := "res://chefes/%s_%s.png" % [Bosses.IDS[Bosses.idx(w)], "hurt" if beaten else "idle0"]
		if ResourceLoader.exists(path):
			var tex: Texture2D = load(path)
			var spr := _sprite(tex, BOSS_FEET[w], BOSS_SIZE[w])
			spr.offset = Vector2(0, -tex.get_height() * 0.5)
			if beaten:
				spr.modulate = Color(0.68, 0.68, 0.78)
	for p in range(PAGE_2 if second else 0, Worlds.TOTAL if second else PAGE_2):
		var pos := node_pos(p)
		var done := Save.phase_stars(_player, p) & 1 != 0
		var open := done or p <= reached
		var coin := _sprite(COIN_DONE if done else (COIN_OPEN if open else COIN_LOCKED), pos + Vector2(0, -4), COIN)
		_coins.append(coin)
		if not open:
			continue
		var num := UiKit.label(str(p + 1), 76, Color.WHITE, Vector2(-100, -66), Vector2(200, 106))
		num.add_theme_constant_override("outline_size", 22)
		coin.add_child(num)
		var got := Save.star_count(_player, p)
		for s in 3:
			_sprite(STAR_ON if s < got else STAR_OFF, pos + Vector2(-31.0 + float(s) * 31.0, 46.0 if s == 1 else 40.0), 0.5)
	_hero = Avatars.build_hero(_player, _dyn, true)
	var hs := Players.hero_scale(_player) * 0.74
	_hero["root"].scale = Vector2(hs, hs)


## Antes de correr: escolhe em qual mundo aberto comecar (o ultimo ja vem marcado).
func open_pick(player: int) -> void:
	travelling = false
	_player = player
	_t = 0.0
	_open_worlds = Save.worlds_open(player)
	_world = _open_worlds - 1
	visible = true
	_fill(_world * Worlds.PER_WORLD)
	_refresh_pick()


func _refresh_pick() -> void:
	_title.text = Worlds.NAMES[_world]
	_hint.text = "Botão A: correr!     Setas: trocar de mundo     B: voltar" if _open_worlds > 1 else "Botão A: correr!     B: voltar"
	_from = _world * Worlds.PER_WORLD
	_to = _from
	_path = _route(_from, _to)


## Entre fases: o heroi vai de 'from' ate 'to' e a corrida segue.
func open_travel(player: int, from: int, to: int) -> void:
	travelling = true
	_player = player
	_t = 0.0
	_from = from
	_to = to
	_path = _route(from, to)
	visible = true
	_fill(to)
	var left := Worlds.PER_WORLD - 1 - to % Worlds.PER_WORLD
	_title.text = "Fase %d: %s" % [to + 1, Biomes.name_of(Worlds.biome_of(to))]
	if left == 0:
		_hint.text = "Chegou o castelo do chefão: %s!" % Bosses.name_of(to / Worlds.PER_WORLD)
	elif to % Worlds.PER_WORLD == 0:
		_hint.text = "%s! Mais difícil e com desafios novos!" % Worlds.NAMES[to / Worlds.PER_WORLD]
	else:
		_hint.text = "Falta%s %d fase%s para o castelo do chefão!" % ["" if left == 1 else "m", left, "" if left == 1 else "s"]


func close() -> void:
	visible = false


func update(delta: float) -> bool:
	_t += delta
	var dur := TRAVEL_WORLD if _path.size() > 2 else TRAVEL
	var k := clampf((_t - 0.4) / dur, 0.0, 1.0) if travelling else 1.0
	var p := _along(_path, k)
	for i in _coins.size():
		var sc := COIN * (1.08 + 0.06 * sin(_t * 5.0)) if i == _to - (PAGE_2 if _page2.visible else 0) else COIN
		_coins[i].scale = Vector2(sc, sc)
	var hop := absf(sin(k * PI * (6.0 if _path.size() > 2 else 3.0))) * 46.0 if travelling and k < 1.0 else absf(sin(_t * 5.0)) * 14.0
	var rt: Node2D = _hero["root"]
	rt.position = p + Vector2(0, -20.0 - hop)
	Avatars.set_pose(_hero, "jump" if hop > 12.0 else "stand", _player)
	if travelling:
		if _t > dur + 1.6 or (_t > 0.9 and Input.is_action_just_pressed("jump")):
			go.emit(_to)
			return true
		return false
	if _t < 0.25:
		return false
	if Input.is_action_just_pressed("left") and _world > 0:
		_world -= 1
		Sound.play("blip")
		_fill(_world * Worlds.PER_WORLD if _world == Worlds.COUNT - 1 else mini(_open_worlds - 1, 2) * Worlds.PER_WORLD)
		_refresh_pick()
	elif Input.is_action_just_pressed("right") and _world < _open_worlds - 1:
		_world += 1
		Sound.play("blip")
		_fill(_world * Worlds.PER_WORLD if _world == Worlds.COUNT - 1 else mini(_open_worlds - 1, 2) * Worlds.PER_WORLD)
		_refresh_pick()
	elif Input.is_action_just_pressed("jump"):
		go.emit(_to)
		return true
	elif Input.is_action_just_pressed("cancel"):
		closed.emit()
		return true
	return false
