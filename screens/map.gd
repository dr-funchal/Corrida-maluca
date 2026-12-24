extends Node2D
## Mapa da aventura: uma terra so, que anda para o lado. Cada mundo e um trecho (mapa/mundo_N.png, feitos por
## tools/preparar_mapa.gd) com 5 fases na estrada, o castelo do chefao e a estrela da descida ate o mundo seguinte.
## Depois do ultimo mundo vem a Terra Adormecida (lugar dos mundos de expansao) e a praca da festa final.
## Modo "escolher" (antes de correr): esquerda/direita passeiam pelos mundos; so corre nos que ja estao abertos.
## Modo "viajar" (entre fases): o heroi pula ate a proxima fase e a corrida continua sozinha.
##
## MUNDO NOVO: aumente Worlds.COUNT, desenhe o trecho com o prompt de expansao e ponha o quadro antes da Terra
## Adormecida em ORDER (tools/preparar_mapa.gd). Este arquivo se ajusta sozinho.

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
const Modes = preload("res://data/modes.gd")

const W := 1280.0
const TILE := 720.0            # largura de um trecho
const TILES := Worlds.COUNT + 1
const MEDALS := [Color(0.80, 0.50, 0.25), Color(0.80, 0.84, 0.90), Color(1.0, 0.80, 0.20)]
const Niveis = preload("res://data/niveis.gd")
const TRAVEL := 1.3
const TRAVEL_WORLD := 2.4      # troca de mundo: passa pela estrela da descida

const COIN_LOCKED = preload("res://mapa/bloqueada.png")
const COIN_OPEN = preload("res://mapa/atual.png")
const COIN_DONE = preload("res://mapa/concluida.png")
const STAR_ON = preload("res://mapa/estrela.png")
const STAR_OFF = preload("res://mapa/estrela_apagada.png")
const COIN := 0.46             # escala dos medalhoes

## plataformas de um trecho (iguais em todos) e a estrela da descida
const SPOTS: Array[Vector2] = [Vector2(68, 367), Vector2(193, 405), Vector2(312, 390), Vector2(422, 327), Vector2(547, 327)]
const STAR_SPOT := Vector2(633, 436)
const BOSS_FEET := Vector2(652, 330)
const BOSS_SIZE := [0.36, 0.33, 0.32, 0.36, 0.36]
const PODIUM := Vector2(608, 322)      # na praca da festa
const RIDES := {"rio": "tras_boia", "neve": "tras_treno", "ceu": "tras_nuvem", "china": "p_dragaobarco", "restaurante": "p_bandeja",
	"deserto": "p_prancha", "espaco": "p_disco",
	"pirata": "p_barco", "mar": "p_tartaruga", "mina": "p_carrinho",
	"metro": "p_metro", "patinete": "p_patinete", "rolima": "p_rolima", "sena": "p_bateau", "lambreta": "p_lambreta"}

var travelling := false
var _land: Node2D              # tudo que rola
var _dyn: Node2D
var _hero: Dictionary = {}
var _title: Label
var _hint: Label
var _arrow_l: Node2D
var _arrow_r: Node2D
var _player := 0
var _open_worlds := 1
var _world := 0                # trecho mostrado; >= Worlds.COUNT: expansao e festa
var _to := 0
var _t := 0.0
var _coins: Array[Sprite2D] = []
var _path := PackedVector2Array()
var _walk := 1.0               # modo escolher: o heroi caminha ate o mundo novo


func setup() -> void:
	_land = Node2D.new()
	add_child(_land)
	for i in TILES:
		var s := Sprite2D.new()
		s.texture = load("res://mapa/trecho_%d.png" % (i + 1))   # tools/emendar_mapa.gd
		s.centered = false
		s.position.x = float(i) * TILE
		_land.add_child(s)
	_dyn = Node2D.new()
	_land.add_child(_dyn)
	_title = UiKit.label("", 50, Color(1, 0.88, 0.35), Vector2(0, 8), Vector2(W, 66))
	_title.add_theme_constant_override("outline_size", 16)
	add_child(_title)
	_hint = UiKit.label("", 28, Color.WHITE, Vector2(0, 672), Vector2(W, 40))
	_hint.add_theme_constant_override("outline_size", 12)
	add_child(_hint)
	for d in [-1.0, 1.0]:
		var a: ShapeS = ShapeS.new()
		a.painter = _paint_arrow.bind(d)
		a.position = Vector2(640.0 + d * 575.0, 500.0)
		add_child(a)
		if d < 0.0:
			_arrow_l = a
		else:
			_arrow_r = a
	visible = false


static func _paint_arrow(c: CanvasItem, d: float) -> void:
	c.draw_circle(Vector2.ZERO, 40.0, Color.WHITE)
	c.draw_circle(Vector2.ZERO, 35.0, Color(0.95, 0.55, 0.12))
	c.draw_colored_polygon(PackedVector2Array([Vector2(18.0 * d, 0), Vector2(-11.0 * d, -20), Vector2(-11.0 * d, 20)]), Color.WHITE)


static func node_pos(phase: int) -> Vector2:
	var w := Worlds.world_of(phase)
	return SPOTS[phase - Worlds.first_of(w)] + Vector2(float(w) * TILE, 0)


## Onde o heroi fica em cada trecho: 1a fase do mundo, 1a plataforma da Terra Adormecida ou o podio.
static func _spot(w: int) -> Vector2:
	if w == TILES - 1:
		return PODIUM + Vector2(float(w) * TILE, 0)
	return node_pos(Worlds.first_of(w))


## Caminho entre duas fases; na troca de mundo passa pela estrela da descida.
static func _route(from: int, to: int) -> PackedVector2Array:
	var pts := PackedVector2Array([node_pos(from)])
	if to == from + 1 and to == Worlds.first_of(Worlds.world_of(to)):
		var off := Vector2(float(Worlds.world_of(from)) * TILE, 0)
		pts.append_array([STAR_SPOT + off, Vector2(TILE, 362) + off])
	if to != from:
		pts.append(node_pos(to))
	return pts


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
	for w in Worlds.COUNT:
		var off := Vector2(float(w) * TILE, 0)
		# chefao vencido aparece tonto e apagadinho
		var last := Worlds.first_of(w) + Worlds.size_of(w) - 1   # no castelo fica o ultimo chefao do trecho
		var beaten := Save.phase_stars(_player, last) & 1 != 0
		var path := "res://chefes/%s_%s.png" % [Bosses.IDS[Bosses.idx(Worlds.boss_of(last))], "hurt" if beaten else "idle0"]
		if ResourceLoader.exists(path):
			var tex: Texture2D = load(path)
			var spr := _sprite(tex, BOSS_FEET + off, BOSS_SIZE[w % BOSS_SIZE.size()])
			spr.offset = Vector2(0, -tex.get_height() * 0.5)
			if beaten:
				spr.modulate = Color(0.68, 0.68, 0.78)
	for p in Worlds.TOTAL:
		var pos := node_pos(p)
		var done := Save.phase_stars(_player, p) & 1 != 0
		var open := done or p <= reached
		var coin := _sprite(COIN_DONE if done else (COIN_OPEN if open else COIN_LOCKED), pos + Vector2(0, -6), COIN)
		_coins.append(coin)
		if not open:
			continue
		var num := UiKit.label(str(p + 1), 76, Color.WHITE, Vector2(-100, -66), Vector2(200, 106))
		num.add_theme_constant_override("outline_size", 22)
		coin.add_child(num)
		var md := Save.medal(_player, p)
		if md > 0:
			var dot: ShapeS = ShapeS.new()
			var mc: Color = MEDALS[md - 1]
			dot.painter = func(c: CanvasItem) -> void:
				c.draw_circle(Vector2.ZERO, 14.0, Color.WHITE)
				c.draw_circle(Vector2.ZERO, 10.5, mc)
			dot.position = pos + Vector2(-42, -40)
			_dyn.add_child(dot)
		var got := Save.star_count(_player, p)
		for s in 3:
			_sprite(STAR_ON if s < got else STAR_OFF, pos + Vector2(-29.0 + float(s) * 29.0, 43.0 if s == 1 else 37.0), 0.46)
	for p in Modes.DESCENT:   # o brinquedo marca as fases que tem descida
		_sprite(load("res://cenarios/%s.png" % RIDES[Modes.DESCENT[p]]), node_pos(p) + Vector2(48, -48), 0.2)
	var cup := _sprite(preload("res://mapa/final_trofeu.png"), PODIUM + Vector2(float(TILES - 1) * TILE - 78.0, -34.0), 0.42)
	if Save.wins(_player) == 0:
		cup.modulate = Color(0.25, 0.22, 0.40, 0.75)   # so a sombra, ate vencer o jogo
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
	_fill(Worlds.first_of(_open_worlds - 1))
	_path = PackedVector2Array([_spot(_world), _spot(_world)])
	_walk = 1.0
	_refresh_pick()
	_look(_spot(_world), 1.0)


func _refresh_pick() -> void:
	_to = Worlds.first_of(_world) if _world < _open_worlds else -1
	_arrow_l.visible = _world > 0
	_arrow_r.visible = _world < TILES - 1
	if _world < _open_worlds:
		_title.text = Worlds.NAMES[_world]
		_hint.text = "Botão A: correr!     Setas: passear pelo mapa     B: voltar"
	elif _world < Worlds.COUNT:
		_title.text = Worlds.NAMES[_world]
		_hint.text = "Fechado! Vença o chefão do mundo anterior     B: voltar"
	else:
		_title.text = "Festa Final"
		_hint.text = "A taça é sua! Parabéns!     B: voltar" if Save.wins(_player) > 0 else "Vença todos os chefões para ganhar a taça!     B: voltar"


## Entre fases: o heroi vai de 'from' ate 'to' e a corrida segue.
func open_travel(player: int, from: int, to: int) -> void:
	travelling = true
	_player = player
	_t = 0.0
	_to = to
	_path = _route(from, to)
	_arrow_l.visible = false
	_arrow_r.visible = false
	visible = true
	_fill(to)
	_look(node_pos(from), 1.0)
	var wd := Worlds.world_of(to)
	var left := Worlds.first_of(wd) + Worlds.size_of(wd) - 1 - to
	_title.text = "Fase %d: %s" % [to + 1, Biomes.name_of(Worlds.biome_of(to))]
	if Worlds.is_boss(to) and left > 0:
		_hint.text = "No fim da fase: %s!" % Bosses.name_of(Worlds.boss_of(to))
	elif left == 0 and Worlds.is_boss(to):
		_hint.text = "Chegou o castelo do chefão: %s!" % Bosses.name_of(Worlds.boss_of(to))
	elif to == Worlds.first_of(wd):
		_hint.text = "%s! Mais difícil e com desafios novos!" % Worlds.NAMES[wd]
	elif left == 0:
		_hint.text = "Última fase deste mundo!"
	else:
		_hint.text = "Falta%s %d fase%s para o castelo do chefão!" % ["" if left == 1 else "m", left, "" if left == 1 else "s"]


func close() -> void:
	visible = false


## Camera: centraliza o trecho onde esta o ponto, sem passar das pontas do mapa.
func _look(p: Vector2, k: float) -> void:
	var mid := (floorf(p.x / TILE) + 0.5) * TILE
	var want := clampf(lerpf(mid, p.x, 0.25) - W * 0.5, 0.0, TILE * float(TILES) - W)
	_land.position.x = -lerpf(-_land.position.x, want, k)


func _step(d: int) -> void:
	var to := clampi(_world + d, 0, TILES - 1)
	if to == _world:
		return
	var here := _along(_path, smoothstep(0.0, 1.0, _walk))
	_world = to
	_path = PackedVector2Array([here, _spot(_world)])
	_walk = 0.0
	Sound.play("blip")
	_refresh_pick()


func update(delta: float) -> bool:
	_t += delta
	var dur := TRAVEL_WORLD if _path.size() > 2 else TRAVEL
	var moving := false
	var p: Vector2
	var beat := 0.0
	if travelling:
		var k := clampf((_t - 0.4) / dur, 0.0, 1.0)
		p = _along(_path, k)
		moving = k < 1.0
		beat = k * (6.0 if _path.size() > 2 else 3.0)
	else:
		_walk = minf(_walk + delta / 0.7, 1.0)
		p = _along(_path, smoothstep(0.0, 1.0, _walk))
		moving = _walk < 1.0
		beat = _walk * 3.0
	for i in _coins.size():
		var sc := COIN * (1.08 + 0.06 * sin(_t * 5.0)) if i == _to else COIN
		_coins[i].scale = Vector2(sc, sc)
	var hop := absf(sin(beat * PI)) * 46.0 if moving else absf(sin(_t * 5.0)) * 14.0
	var rt: Node2D = _hero["root"]
	rt.position = p + Vector2(0, -20.0 - hop)
	Avatars.set_pose(_hero, "jump" if hop > 12.0 else "stand", _player)
	_look(p, 1.0 - exp(-5.0 * delta))
	_arrow_l.position.x = 65.0 + sin(_t * 4.0) * 5.0
	_arrow_r.position.x = 1215.0 - sin(_t * 4.0) * 5.0
	if travelling:
		if _t > dur + 1.6 or (_t > 0.9 and Input.is_action_just_pressed("jump")):
			go.emit(_to)
			return true
		return false
	if _t < 0.25:
		return false
	if Input.is_action_just_pressed("left"):
		_step(-1)
	elif Input.is_action_just_pressed("right"):
		_step(1)
	elif Input.is_action_just_pressed("jump"):
		if _to >= 0:
			go.emit(_to)
			return true
		Sound.play("hit")
	elif Input.is_action_just_pressed("cancel"):
		closed.emit()
		return true
	return false
