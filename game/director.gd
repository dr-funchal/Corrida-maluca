extends RefCounted
## Diretor das corridas: cria, move e remove obstaculos, passaros e itens, escolhendo padroes
## pelas tabelas de data/ (patterns, obstacles, birds, biomes). Avisa o jogo por sinais:
##   hit(o): o heroi bateu | smashed(o): o superpoder destruiu | item_taken(it): pegou um item.
## Para criar um padrao novo: acrescente em data/patterns.gd e um "match" em _spawn_pattern.

signal hit(o)
signal smashed(o)
signal item_taken(it)
signal zone_touched(o)   # gelo ou gelatina: nao machuca, muda o movimento
signal broke(o)          # caixote (pisao) ou parede (arrancada) quebrados

const UiKit = preload("res://screens/ui_kit.gd")
const Costumes = preload("res://data/costumes.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Pictures = preload("res://pictures.gd")
const Biomes = preload("res://data/biomes.gd")
const Obstacles = preload("res://data/obstacles.gd")
const Birds = preload("res://data/birds.gd")
const Patterns = preload("res://data/patterns.gd")
const Pool = preload("res://core/pool.gd")

const GROUND_Y := 596.0
const SPAWN_X := 1440.0
const MAX_LIVES := 5

## Itens: 0 maca, 1 coracao, 2 estrela, 3 escudo, 4 companheiro, 5 montaria, 6 balde de agua (desafio do dragao)
const K_APPLE := 0
const K_HEART := 1
const K_STAR := 2
const K_SHIELD := 3
const K_PET := 4
const K_MOUNT := 5
const K_BUCKET := 6
## a novidade de cada cenario aparece sempre: um a cada SIGN_EVERY desafios
const SIGNATURE := ["hole", "hopper", "ice", "jelly", "meteor", "jelly", "hole", "meteor", "hopper", "ice", "hopper", "ice", "hopper",
	"roller", "hopper", "roller", "hole",
	"sequencia", "sequencia", "sequencia", "sequencia", "sequencia"]
## desenho proprio de cada novidade no 4o mundo: [padrao de sempre] -> obstaculo do cenario
const SKIN := {5: {"jelly": "pudding"}, 6: {"hole": "river"}, 7: {"meteor": "firework"}, 9: {"ice": "wax"}, 11: {"ice": "lago"}}
const MONSTERS := ["bau", "mao", "caixa", "fliperama"]   # Mansao do Susto e Cidade
const FLYER := {11: "coruja", 12: "morcego", 13: "papagaio_voa", 14: "aguaviva", 15: "ptero_voa", 16: "morcego_voa",
	17: "pombo", 18: "drone", 19: "gaivota", 20: "balao_paris", 21: "andorinha"}   # nestes cenarios a abelha e outro bicho
const SIGN_EVERY := 4
const HERO_X := 270.0


class Obs:
	var key: String = ""
	var node: Node2D
	var wing: Node2D
	var art: Node2D          # parte que gira (meteoro, pedregulho)
	var shadow: Node2D       # sombra no chao (meteoro caindo)
	var kind: String = ""
	var x: float = 0.0
	var hw: float = 30.0
	var ht: float = 60.0
	var cy: float = 0.0
	var cy0: float = 0.0
	var cy1: float = 0.0
	var fly: bool = false
	var dead: bool = false
	var low: bool = false
	var high: bool = false
	var dive: bool = false
	var fall: bool = false   # cai do ceu
	var lob: bool = false    # arremessado (parabola)
	var landed: bool = false
	var hop: float = 0.0     # altura do pulinho (obstaculo de chao que quica)
	var lift: float = 0.0
	var vx_extra: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var phase: float = 0.0
	var zone: String = ""    # "ice" ou "jelly"
	var used: bool = false
	var flat: bool = false   # buraco: o superpoder passa por cima


class Item:
	var key: String = ""
	var node: Node2D
	var kind: int = 0
	var x: float = 0.0
	var y: float = 0.0
	var phase: float = 0.0
	var vy: float = 0.0      # > 0: item caindo (chuva de macas)
	var ty: float = 0.0      # altura onde para de cair
	var scatter: bool = false  # maca solta ao bater (quica e some)
	var vx: float = 0.0
	var gvy: float = 0.0
	var arm: float = 0.0
	var ttl: float = 0.0


var obstacles: Array = []
var items: Array = []

# estado do jogo, atualizado pelo main antes de cada update()
var time := 0.0
var dphase := 0
var dtime := 0.0
var biome := 0
var lives := 3
var shield := false
var pet_id := "toto"      # qual companheiro aparece na bolha
var want_pet := false      # o companheiro pode aparecer (tem, esta equipado e juntou macas)
var want_mount := false
var ease := 1.0
var wld := 0               # mundo da aventura (0..3): libera padroes novos
var adapt := 1.0           # ajuste automatico: menor = mais espaco entre os desafios
var air_k := 1.0           # tempo de pulo relativo (maior no Espaco): afasta os obstaculos
var moves: Array = []      # movimentos que a pessoa tem (game/movimentos.gd)
var forced: Array = []     # padroes que vem em seguida (aula de um movimento)
var practice := false      # modo treino: nada de itens especiais (escudo, coracao, ajudantes, estrela)

var _rng := RandomNumberGenerator.new()
var rush := false          # onda: desafios mais juntos e sem os faceis
var hold := false          # true = nao cria padroes sozinho (chefao)
var spawn_x := SPAWN_X     # de onde os padroes saem (o chefao muda isso)
var _rain_t := 0.0
var _drop_cd := 0.0
var _obs_root: Node2D
var _item_root: Node2D
var _pool = Pool.new()
var _spawn_cd := 1.6
var _count := 0
var _star_cd := 16.0
var _heart_cd := 11.0
var _shield_cd := 24.0
var _pet_cd := 28.0
var _mount_cd := 48.0


func setup(obs_root: Node2D, item_root: Node2D) -> void:
	_obs_root = obs_root
	_item_root = item_root


## Limpa tudo e prepara uma corrida nova.
func reset(new_ease: float, seed: int = 0) -> void:
	clear()
	if seed != 0:
		_rng.seed = seed
	else:
		_rng.randomize()
	hold = false
	rush = false
	spawn_x = SPAWN_X
	_rain_t = 0.0
	ease = new_ease
	_spawn_cd = 1.6
	_count = 0
	_star_cd = 16.0
	_heart_cd = 11.0
	_shield_cd = 24.0 * ease
	_pet_cd = 28.0
	_mount_cd = 48.0
	forced.clear()


func clear() -> void:
	for o in obstacles:
		_pool.release(o.key, o.node)
	obstacles.clear()
	for it in items:
		_pool.release(it.key, it.node)
	items.clear()


## hero: {rect, center, collide (pode bater/pegar), smash (superpoder), playing}
func update(delta: float, sp: float, hero: Dictionary) -> void:
	_spawn_logic(delta, sp)
	_update_obstacles(delta, sp, hero)
	_update_items(delta, sp, hero)


## Chuva de macas: por 'duration' segundos so caem macas (sem obstaculos).
func start_rain(duration: float) -> void:
	_rain_t = duration
	Events.rain_started.emit()


func raining() -> bool:
	return _rain_t > 0.0


## Menos obstaculos na tela de uma vez (vitoria num desafio): os que restam saem voando.
func vanish() -> void:
	for o in obstacles:
		o.dead = true
		o.vx = 420.0
		o.vy = -600.0


## Ajuda quem esta com dificuldade: o proximo coracao vem logo.
func help_heart() -> void:
	_heart_cd = minf(_heart_cd, 1.0)


## Cria agora um padrao da tabela (usado pelo chefao). Devolve o comprimento extra.
func spawn_now(pat: String, sp: float) -> float:
	return _spawn_pattern(pat, sp)


## Bolha com a figura 3D do ajudante (companheiro ou montaria).
func _bubble(icon: String, col: Color) -> Node2D:
	var n := _make_shape(func(c: CanvasItem) -> void:
		c.draw_circle(Vector2.ZERO, 38.0, Color(col, 0.4))
		c.draw_arc(Vector2.ZERO, 38.0, 0.0, TAU, 32, col.lightened(0.5), 4.0))
	n.add_child(UiKit.icon(icon, Vector2(0, -2), 64))
	return n


func _make_shape(painter: Callable) -> ShapeS:
	var s: ShapeS = ShapeS.new()
	s.painter = painter
	return s


func obs_rect(o: Obs) -> Rect2:
	if o.fly:
		return Rect2(o.x - o.hw + 6.0, o.cy - o.ht / 2.0 + 6.0, o.hw * 2.0 - 12.0, o.ht - 12.0)
	return Rect2(o.x - o.hw + 4.0, GROUND_Y - o.lift - o.ht + 4.0, o.hw * 2.0 - 8.0, o.ht - 4.0)


# --------------------------------------------------------------------- criar

func _add_ground(kind: String, x: float) -> Obs:
	var o := Obs.new()
	o.kind = kind
	var d: Array = Obstacles.DEF[kind]
	o.hw = d[0]
	o.ht = d[1]
	o.x = x
	o.key = kind
	o.phase = _rng.randf() * TAU
	var painter := func(c: CanvasItem) -> void: Art.obstacle(c, kind)
	o.node = _pool.acquire(kind, _obs_root, func() -> Node2D: return _make_shape(painter))
	o.node.position = Vector2(x, GROUND_Y)
	obstacles.append(o)
	return o


func _add_bird(kind: String, x: float, cy: float) -> Obs:
	var d: Dictionary = Birds.DEF[kind]
	var o := Obs.new()
	o.kind = kind
	o.fly = true
	o.x = x
	o.cy = cy
	o.cy0 = cy
	o.cy1 = cy
	o.phase = _rng.randf() * TAU
	o.hw = d["hw"]
	o.ht = d["ht"]
	o.low = d.get("low", false)
	o.high = d.get("high", false)
	o.vx_extra = d.get("vx_extra", 0.0)
	o.key = kind
	if FLYER.has(biome) and (kind == "bee" or biome >= Biomes.PIRATES):   # na Expedicao, todo voador e da fase
		var who: String = FLYER[biome]
		o.key = who
		o.node = _pool.acquire(who, _obs_root, func() -> Node2D:
			var owl := Node2D.new()
			owl.add_child(Node2D.new())   # no lugar da asa que bate rapido
			owl.add_child(_make_shape(func(c: CanvasItem) -> void: Art.obstacle(c, who)))
			if Pictures.has(who + "_2"):   # dois quadros: asas (ou helices) mexendo
				owl.add_child(_make_shape(func(c: CanvasItem) -> void: Art.obstacle(c, who + "_2")))
			return owl)
	elif d.get("bee", false):
		o.node = _pool.acquire(kind, _obs_root, func() -> Node2D:
			var bee := _make_shape(func(c: CanvasItem) -> void: Art.bee(c))
			bee.add_child(_make_shape(func(c: CanvasItem) -> void: Art.bee_wing(c)))
			return bee)
	else:
		var body: Color = d["body"]
		var belly: Color = d["belly"]
		var wing: Color = d["wing"]
		var sc: float = d["scale"]
		o.node = _pool.acquire(kind, _obs_root, func() -> Node2D:
			var bird := _make_shape(func(c: CanvasItem) -> void: Art.bird(c, body, belly, sc))
			var w := _make_shape(func(c: CanvasItem) -> void: Art.bird_wing(c, wing, sc))
			w.position = Vector2(2, 0)
			bird.add_child(w)
			return bird)
	o.wing = o.node.get_child(0)
	o.wing.scale = Vector2.ONE
	o.node.position = Vector2(x, cy)
	obstacles.append(o)
	return o


## Obstaculo que se desenha centrado (meteoro, pedregulho): no com 'arte' que gira e sombra opcional.
## kinds "proj_*" usam a imagem chefes/<kind>.png (projeteis dos chefoes).
func _add_flying_rock(kind: String, x: float, cy: float, with_shadow: bool) -> Obs:
	var d: Array = Obstacles.DEF[kind]
	var o := Obs.new()
	o.kind = kind
	o.key = kind
	o.fly = true
	o.low = true
	o.x = x
	o.cy = cy
	o.cy0 = cy
	o.hw = d[0]
	o.ht = d[1]
	o.phase = _rng.randf() * TAU
	o.node = _pool.acquire(kind, _obs_root, func() -> Node2D:
		var n := Node2D.new()
		if kind.begins_with("proj_"):
			var spr := Sprite2D.new()
			spr.texture = load("res://chefes/%s.png" % kind)
			spr.scale = Vector2(0.72, 0.72)
			n.add_child(spr)
		else:
			n.add_child(_make_shape(func(c: CanvasItem) -> void: Art.obstacle(c, kind)))
		n.add_child(_make_shape(func(c: CanvasItem) -> void: Art.shadow(c)))
		return n)
	o.art = o.node.get_child(0)
	o.art.rotation = 0.0
	o.shadow = o.node.get_child(1)
	o.shadow.visible = with_shadow
	o.node.position = Vector2(x, cy)
	obstacles.append(o)
	return o


## Projetil do chefao: sai de 'from' em parabola e depois rola pelo chao.
## 'proj' = "rock", "energy" ou "fire" (imagem em chefes/); sem imagem usa o pedregulho de codigo.
func lob(from: Vector2, proj: String = "") -> void:
	var kind := "boulder"
	if proj != "" and ResourceLoader.exists("res://chefes/proj_%s.png" % proj):
		kind = "proj_" + proj
	var o := _add_flying_rock(kind, from.x, from.y, false)
	o.lob = true
	# baixo e curto: toca o chao bem antes do heroi e chega rolando, para dar tempo de pular
	o.vy = -150.0
	o.vx_extra = 150.0


func _spawn_item(kind: int, x: float, y: float, fall: float = 0.0) -> Item:
	var it := Item.new()
	it.kind = kind
	it.x = x
	it.y = y
	it.phase = _rng.randf() * TAU
	it.key = "item%d" % kind if kind != K_PET else "item_" + pet_id
	it.vy = fall
	it.ty = y
	it.node = _pool.acquire(it.key, _item_root, func() -> Node2D:
		match kind:
			K_APPLE:
				return _make_shape(func(c: CanvasItem) -> void: Art.apple(c))
			K_HEART:
				return _make_shape(func(c: CanvasItem) -> void: Art.heart(c))
			K_SHIELD:
				return _make_shape(func(c: CanvasItem) -> void: Art.shield_item(c))
			K_PET:
				return _bubble(Costumes.PETS[pet_id], Color(1.0, 0.7, 0.85))
			K_MOUNT:
				return _bubble("orion", Color(1.0, 0.9, 0.4))
			K_BUCKET:
				return _make_shape(func(c: CanvasItem) -> void: Art.bucket(c))
		return _make_shape(func(c: CanvasItem) -> void: Art.star(c)))
	it.node.position = Vector2(x, y)
	if fall > 0.0:
		it.y = -60.0 - _rng.randf() * 160.0
	items.append(it)
	return it


## Balde de agua com uma bola de fogo: no alto (pular o fogo do chao) ou embaixo (abaixar sob o fogo).
func spawn_bucket(up: bool, _sp: float) -> void:
	var fire := _add_flying_rock("proj_fire", spawn_x, GROUND_Y - (36.0 if up else 158.0), false)
	fire.low = up
	fire.art.rotation = 0.0
	_spawn_item(K_BUCKET, spawn_x, GROUND_Y - (250.0 if up else 46.0))


## Bola de fogo reta, na altura da cabeca: e preciso abaixar.
func fireball(x: float) -> void:
	var o := _add_flying_rock("proj_fire", x, GROUND_Y - 158.0, false)
	o.low = false
	o.vx_extra = 120.0


## Meteoros com sombra, um por pulo. Devolve o comprimento extra.
func quake(x: float, sp: float, n: int = 2) -> float:
	var off := sp * 1.05 * air_k + 60.0
	for i in n:
		var m := _add_flying_rock(_skin("meteor"), x + float(i) * off, -80.0, true)
		m.fall = true
		m.vy = 1100.0
	return off * float(n - 1)


## Posicao de saida para algo com velocidade propria chegar ao heroi junto com um obstaculo parado, + 'late' s.
func _sync_x(sp: float, extra: float, late: float = 0.0) -> float:
	return HERO_X + ((spawn_x - HERO_X) / sp + late) * (sp + extra)


## Maçãs que escapam quando o heroi bate (estilo Sonic): quicam e somem em ~3 s.
func scatter_apples(pos: Vector2, n: int) -> void:
	for i in n:
		var it := _spawn_item(K_APPLE, pos.x, pos.y)
		it.scatter = true
		it.vx = _rng.randf_range(-300.0, 340.0)
		it.gvy = _rng.randf_range(-820.0, -420.0)
		it.arm = 0.45
		it.ttl = 3.4


func _apple_arc(cx: float, n: int) -> void:
	for i in n:
		var f := float(i) / float(maxi(n - 1, 1))
		_spawn_item(K_APPLE, cx - float(n - 1) * 31.0 + float(i) * 62.0, GROUND_Y - 80.0 - sin(f * PI) * 150.0)


func _apple_row(cx: float, n: int, y: float) -> void:
	for i in n:
		_spawn_item(K_APPLE, cx - float(n - 1) * 31.0 + float(i) * 62.0, y)


# ------------------------------------------------------------------- padroes

func pick_pattern(exclude: Array = []) -> String:
	var opts: Array = []
	var weights: Array = []
	var total := 0.0
	for p in Patterns.LIST:
		if p["id"] in exclude:
			continue
		if dphase + int(maxf(adapt - 1.0, 0.0) * 10.0) < int(p["min_phase"]) or dtime < float(p["min_time"]):
			continue
		if wld < int(p.get("min_world", 0)):
			continue
		if p.has("biomes") and not (biome in p["biomes"]):
			continue
		if p.has("move") and not (p["move"] in moves):
			continue
		var w := float(p["weight"])
		if p["id"] == "single":
			w *= maxf(0.3, 1.0 - 0.2 * float(dphase)) * (0.0 if rush else 1.0) / (adapt * adapt)
		opts.append(p)
		weights.append(w)
		total += w
	var r := _rng.randf() * total
	for k in opts.size():
		r -= float(weights[k])
		if r <= 0.0:
			return str(opts[k]["id"])
	return "single"


## Cria os obstaculos de um padrao e devolve o comprimento extra que ele ocupa.
func _spawn_pattern(pat: String, sp: float) -> float:
	var x := spawn_x
	var kinds: Array = Biomes.LIST[biome]["obstacles"]
	var extent := 0.0
	var raw := maxf(sp, 200.0)
	sp = raw * air_k   # com pulo mais longo, os obstaculos ficam mais afastados
	match pat:
		"single":
			_add_ground(kinds[_rng.randi() % kinds.size()], x)
			if _rng.randf() < 0.75:
				_apple_arc(x, 5)
		"twins":
			var k: String = kinds[_rng.randi() % kinds.size()]
			if Obstacles.DEF[k][0] > 50.0:
				k = kinds[0]   # largo demais para vir em dupla (jacare, tronco)
			_add_ground(k, x)
			# devagar o pulo cobre menos chao: os dois ficam mais juntos
			var tw := clampf(raw * 0.18, 60.0, 96.0)
			_add_ground(k, x + tw)
			_apple_arc(x + tw * 0.5, 7)
			extent = tw
		"bee":
			_add_bird("bee", x, GROUND_Y - 155.0)
			_apple_row(x, 5, GROUND_Y - 44.0)
		"sparrow":
			Events.bird_spawned.emit("sparrow")
			_add_bird("sparrow", x, GROUND_Y - 82.0)
			_apple_arc(x, 5)
		"eagle":
			Events.bird_spawned.emit("eagle")
			_add_bird("eagle", x, GROUND_Y - 258.0)
			_apple_row(x, 6, GROUND_Y - 44.0)
		"combo":
			_add_ground(kinds[_rng.randi() % kinds.size()], x)
			var off := sp * 1.0 + 160.0
			_add_bird("bee", x + off, GROUND_Y - 155.0)
			_apple_arc(x, 5)
			_apple_row(x + off, 4, GROUND_Y - 44.0)
			extent = off
		"flock":
			Events.bird_spawned.emit("parrot")
			_add_bird("parrot", x, GROUND_Y - 155.0)
			_add_bird("eagle", x + 150.0, GROUND_Y - 250.0)
			_add_bird("bee", x + 300.0, GROUND_Y - 155.0)
			_apple_row(x + 150.0, 7, GROUND_Y - 44.0)
			extent = 300.0
		"diver":
			Events.bird_spawned.emit("diver")
			var d := _add_bird("diver", x, GROUND_Y - 300.0)
			d.cy1 = GROUND_Y - 85.0
			d.dive = true
			d.low = true
		"swift":
			Events.bird_spawned.emit("swift")
			_add_bird("swift", _sync_x(raw, 240.0), GROUND_Y - 155.0)
			_apple_row(x, 4, GROUND_Y - 44.0)
		"roller":
			# obstaculo de chao que vem mais rapido que o cenario
			var r := _add_ground(kinds[_rng.randi() % kinds.size()], _sync_x(raw, 230.0))
			r.vx_extra = 230.0
			_apple_arc(x, 5)
		"hopper":
			# obstaculo de chao que fica pulando: e preciso escolher a hora
			var h := _add_ground(kinds[_rng.randi() % kinds.size()], x)
			h.hop = (60.0 + 15.0 * float(mini(wld, 2))) * (0.5 if ease < 0.8 else 1.0)
			_apple_arc(x + 60.0, 5)
		"hops":
			# tres obstaculos em ritmo: pular, cair e pular de novo
			var k2: String = kinds[_rng.randi() % kinds.size()]
			var off2 := sp * 1.05 + 90.0
			for i in 3:
				_add_ground(k2, x + float(i) * off2)
				_apple_arc(x + float(i) * off2, 4)
			extent = off2 * 2.0
		"zigzag":
			# agachar, pular, agachar
			var off3 := sp * 0.95 + 160.0
			_add_bird("bee", x, GROUND_Y - 155.0)
			_add_ground(kinds[_rng.randi() % kinds.size()], x + off3)
			_add_bird("bee", x + off3 * 2.0, GROUND_Y - 155.0)
			_apple_row(x, 4, GROUND_Y - 44.0)
			_apple_arc(x + off3, 5)
			_apple_row(x + off3 * 2.0, 4, GROUND_Y - 44.0)
			extent = off3 * 2.0
		"sequencia":
			# nas cidades: pular, abaixar e pular dois juntos, sem tempo para respirar
			var off8 := sp * 0.92 + 100.0
			var k8: String = kinds[_rng.randi() % kinds.size()]
			if Obstacles.DEF[k8][0] > 50.0:
				k8 = kinds[0]
			_add_ground(kinds[_rng.randi() % kinds.size()], x)
			_add_bird("bee", x + off8, GROUND_Y - 155.0)
			var tw8 := clampf(raw * 0.16, 60.0, 92.0)
			_add_ground(k8, x + off8 * 2.0)
			_add_ground(k8, x + off8 * 2.0 + tw8)
			_apple_arc(x, 4)
			_apple_row(x + off8, 4, GROUND_Y - 44.0)
			_apple_arc(x + off8 * 2.0 + tw8 * 0.5, 6)
			extent = off8 * 2.0 + tw8
		"gauntlet":
			# chao, passarinho baixo, chao, abelha: tudo seguido
			var off4 := sp * 1.0 + 110.0
			_add_ground(kinds[_rng.randi() % kinds.size()], x)
			Events.bird_spawned.emit("sparrow")
			_add_bird("sparrow", x + off4, GROUND_Y - 82.0)
			_add_ground(kinds[_rng.randi() % kinds.size()], x + off4 * 2.0)
			_add_bird("bee", x + off4 * 3.0, GROUND_Y - 155.0)
			_apple_arc(x, 4)
			_apple_arc(x + off4, 4)
			_apple_arc(x + off4 * 2.0, 4)
			_apple_row(x + off4 * 3.0, 4, GROUND_Y - 44.0)
			extent = off4 * 3.0
		"meteor":
			# meteoros caem do ceu: a sombra no chao avisa onde
			extent = quake(x, raw, 3)
		"meteor_run":
			extent = quake(x, raw, 2)
		"hole":
			_add_hole(x)
			_apple_arc(x, 5)
		"vao":
			# buraco comprido: um pulo so nao alcanca
			var n := clampi(ceili(raw * 1.08 / 118.0), 4, 9)
			for i in n:
				_add_hole(x + float(i) * 116.0)
			extent = float(n - 1) * 116.0
			for i in 6:
				var fv := float(i) / 5.0
				_spawn_item(K_APPLE, x + fv * extent, GROUND_Y - 200.0 - sin(fv * PI) * 110.0)
		"caixote":
			_add_ground("caixote", x)
			_apple_row(x, 3, GROUND_Y - 210.0)
		"parede":
			var wall := "parede_gelo" if biome == 2 or biome == Biomes.WINTER or (_rng.randf() < 0.4 and biome != 3) else "parede_biscoito"
			_add_ground(wall, x)
			_apple_row(x + 190.0, 4, GROUND_Y - 80.0)
			extent = 280.0
		"holes":
			var off5 := sp * 1.05 + 110.0
			for i in 3:
				_add_hole(x + float(i) * off5)
				_apple_arc(x + float(i) * off5, 4)
			extent = off5 * 2.0
		"ice":
			var ic := _add_ground(_skin("ice"), x + 240.0)
			ic.zone = "ice"
			_apple_row(x + 240.0, 6, GROUND_Y - 44.0)
			extent = 480.0
			if wld > 0:
				# depois do gelo, um obstaculo ainda no embalo
				extent = 480.0 + sp * 0.9 + 80.0
				_add_ground(kinds[_rng.randi() % kinds.size()], x + extent)
		"jelly":
			# a gelatina lanca o heroi por ~1,1 s; as macas mostram o caminho no ar
			var j := _add_ground(_skin("jelly"), x)
			j.zone = "jelly"
			for i in 6:
				var f := (float(i) + 0.8) / 6.6
				_spawn_item(K_APPLE, x + f * raw * 1.08, GROUND_Y - 80.0 - sin(f * PI) * 300.0)
			extent = raw * 1.08
			if wld > 0:
				_add_ground(kinds[_rng.randi() % kinds.size()], x + raw * 0.54)
		"crossfire":
			# um vem rolando pelo chao, o outro voando rapido logo atras
			var c1 := _add_ground(kinds[_rng.randi() % kinds.size()], _sync_x(raw, 230.0))
			c1.vx_extra = 230.0
			Events.bird_spawned.emit("swift")
			_add_bird("swift", _sync_x(raw, 240.0, 1.15 * air_k), GROUND_Y - 155.0)
			_apple_arc(x, 5)
			extent = 1.15 * sp
			_apple_row(x + extent, 4, GROUND_Y - 44.0)
		"diverbee":
			Events.bird_spawned.emit("diver")
			var dv := _add_bird("diver", x, GROUND_Y - 300.0)
			dv.cy1 = GROUND_Y - 85.0
			dv.dive = true
			dv.low = true
			extent = sp * 0.95 + 180.0
			_add_bird("bee", x + extent, GROUND_Y - 155.0)
			_apple_row(x + extent, 5, GROUND_Y - 44.0)
		"jumpduck":
			var off6 := sp * 0.95 + 160.0
			for i in 4:
				if i % 2 == 0:
					_add_ground(kinds[_rng.randi() % kinds.size()], x + float(i) * off6)
					_apple_arc(x + float(i) * off6, 4)
				else:
					_add_bird("bee", x + float(i) * off6, GROUND_Y - 155.0)
					_apple_row(x + float(i) * off6, 4, GROUND_Y - 44.0)
			extent = off6 * 3.0
		"marathon":
			# cinco seguidos: chao, chao, abelha, passarinho baixo, chao
			var off7 := sp * 1.05 + 110.0
			for i in 5:
				var mx := x + float(i) * off7
				if i == 2:
					_add_bird("bee", mx, GROUND_Y - 155.0)
					_apple_row(mx, 4, GROUND_Y - 44.0)
				elif i == 3:
					Events.bird_spawned.emit("sparrow")
					_add_bird("sparrow", mx, GROUND_Y - 82.0)
				else:
					_add_ground(kinds[_rng.randi() % kinds.size()], mx)
					_apple_arc(mx, 4)
			extent = off7 * 4.0
	return extent


func _skin(kind: String) -> String:
	return str(SKIN.get(biome, {}).get(kind, kind))


func _add_hole(x: float) -> void:
	var o := _add_ground(_skin("hole"), x)
	o.flat = true


func _spawn_logic(delta: float, sp: float) -> void:
	if _rain_t > 0.0:
		_rain_t -= delta
		_rain_drops(delta)
		return
	if hold:
		return
	_spawn_cd -= delta
	_star_cd -= delta
	_heart_cd -= delta
	_shield_cd -= delta
	_pet_cd -= delta
	_mount_cd -= delta
	if _spawn_cd > 0.0:
		return
	# A cada volta de 5 fases (ciclo) ha menos coracoes, escudos, estrelas e ajudantes (nunca zero) e mais desafios.
	var cyc := dphase / 5
	_count += 1
	var pat := pick_pattern()
	if not forced.is_empty():
		pat = forced.pop_front()
	if forced.is_empty() and pat != "vao" and pat != "caixote" and pat != "parede" and _count % SIGN_EVERY == 2 and dtime > 4.0 and not (biome == 1 and wld == 0):   # no 1o Deserto a novidade e a tempestade
		pat = "holes" if (biome == 0 or biome == 6) and wld > 0 else str(SIGNATURE[biome])
	var extent := _spawn_pattern(pat, sp)
	var gap := _rng.randf_range(780.0, 1150.0) - minf(float(dphase) * 45.0, 260.0) - minf(dtime, 100.0) * 1.2 - float(cyc) * 40.0
	# o espaco minimo acompanha a velocidade: sempre da tempo de cair e pular de novo
	# mais desafio aproxima, mas nunca abaixo do tempo de um pulo inteiro (0,88 s) com folga
	gap = maxf(gap, sp * _rng.randf_range(1.12, 1.35) * air_k + 60.0) / (adapt * (1.25 if rush else 1.0))
	gap = maxf(gap, sp * air_k * (1.0 if ease >= 0.8 else 1.2) + 60.0)
	if biome >= Biomes.CENTRO and ease >= 0.8:
		gap = maxf(gap * 0.86, sp * air_k * 0.98)   # cidades: desafios mais juntos
	_spawn_cd = (gap + extent) / maxf(sp, 200.0)
	var rare_star := minf(1.0 + 0.5 * float(cyc), 2.5)
	var rare_shield := minf(1.0 + 0.6 * float(cyc), 3.0)
	var rare_heart := minf(1.0 + 0.5 * float(cyc), 2.5)
	var rare_help := minf(1.0 + 0.5 * float(cyc), 2.5)
	# item especial no meio do caminho ate o proximo padrao
	var mid := SPAWN_X + extent + gap * 0.5
	if practice:
		if _rng.randf() < 0.6:
			_apple_row(mid, 4, GROUND_Y - 44.0)
	elif _star_cd <= 0.0:
		_spawn_item(K_STAR, mid, GROUND_Y - 80.0)
		_star_cd = _rng.randf_range(24.0, 34.0) * lerpf(1.0, ease, 0.6) * rare_star
	elif _shield_cd <= 0.0 and not shield:
		_spawn_item(K_SHIELD, mid, GROUND_Y - 80.0)
		_shield_cd = _rng.randf_range(34.0, 46.0) * ease * rare_shield
	elif _pet_cd <= 0.0 and want_pet:
		_spawn_item(K_PET, mid, GROUND_Y - 80.0)
		_pet_cd = _rng.randf_range(50.0, 70.0) * rare_help
	elif _mount_cd <= 0.0 and want_mount:
		_spawn_item(K_MOUNT, mid, GROUND_Y - 80.0)
		_mount_cd = _rng.randf_range(65.0, 90.0) * rare_help
	elif _heart_cd <= 0.0 and lives < MAX_LIVES:
		_spawn_item(K_HEART, mid, GROUND_Y - 80.0)
		_heart_cd = _rng.randf_range(16.0, 24.0) * lerpf(1.0, ease, 0.6) * rare_heart
	elif _rng.randf() < 0.5:
		_apple_row(mid, 4, GROUND_Y - 44.0)


func _rain_drops(delta: float) -> void:
	_drop_cd -= delta
	if _drop_cd > 0.0:
		return
	_drop_cd = 0.07
	var x := _rng.randf_range(180.0, 1240.0)
	var low := _rng.randf() < 0.5
	_spawn_item(K_APPLE, x, GROUND_Y - (50.0 if low else 150.0), 360.0)


# ---------------------------------------------------------------- atualizar

func _update_obstacles(delta: float, sp: float, hero: Dictionary) -> void:
	var hr: Rect2 = hero["rect"]
	var i := obstacles.size() - 1
	while i >= 0:
		var o: Obs = obstacles[i]
		if o.dead:
			o.vy += 2200.0 * delta
			o.node.position += Vector2(o.vx - sp, o.vy) * delta
			o.node.rotation += 9.0 * delta
			if o.node.position.y > 900.0 or o.node.position.x < -300.0 or o.node.position.x > 1700.0:
				_pool.release(o.key, o.node)
				obstacles.remove_at(i)
		else:
			if o.fly:
				o.x -= (sp + o.vx_extra) * delta
				if o.lob:
					if not o.landed:
						o.vy += 1100.0 * delta
						o.cy += o.vy * delta
						if o.cy >= GROUND_Y - o.ht / 2.0:
							o.cy = GROUND_Y - o.ht / 2.0
							o.landed = true
				elif o.fall:
					if not o.landed and o.x < 1300.0:
						o.cy += o.vy * delta
						if o.cy >= GROUND_Y - o.ht / 2.0:
							o.cy = GROUND_Y - o.ht / 2.0
							o.landed = true
							if o.shadow != null:
								o.shadow.visible = false
				else:
					var by := o.cy0
					if o.dive:
						by = lerpf(o.cy0, o.cy1, smoothstep(1150.0, 560.0, o.x))
					var amp := 12.0 if o.high else 8.0
					o.cy = by + sin(time * 5.0 + o.phase) * amp
				o.node.position = Vector2(o.x, o.cy)
				if o.node.get_child_count() == 3:
					var second := fmod(time * 6.0 + o.phase, 1.0) > 0.5
					o.node.get_child(1).visible = not second
					o.node.get_child(2).visible = second
				if o.wing != null:
					o.wing.scale.y = 0.35 + 0.65 * absf(sin(time * 30.0 + o.phase))
				if o.art != null:
					if (o.fall and not o.landed or o.lob) and o.kind != "proj_fire":
						o.art.rotation += 6.0 * delta
					if o.shadow != null and o.shadow.visible:
						o.shadow.position = Vector2(0.0, GROUND_Y + 4.0 - o.cy)
						o.shadow.rotation = -o.node.rotation
			else:
				o.x -= (sp + o.vx_extra) * delta
				o.lift = absf(sin(time * 3.4 + o.phase)) * o.hop if o.hop > 0.0 else 0.0
				o.node.position = Vector2(o.x, GROUND_Y - o.lift)
				if o.kind in MONSTERS:   # respira de longe e da o bote quando o heroi chega perto
					var near := clampf((620.0 - o.x) / 200.0, 0.0, 1.0)
					var puff := sin(time * lerpf(4.0, 15.0, near) + o.phase) * lerpf(0.03, 0.09, near) + 0.07 * near
					o.node.scale = Vector2(1.0 - puff * 0.5, 1.0 + puff)
					o.node.rotation = -0.08 * near
			if o.x < -maxf(260.0, o.hw + 20.0):
				_pool.release(o.key, o.node)
				obstacles.remove_at(i)
			elif o.kind in hero.get("break", []) and hr.intersects(obs_rect(o)):
				o.dead = true
				o.vx = 0.0
				o.vy = -5000.0   # sai da tela na hora: quem aparece e a figura quebrada
				o.node.position.y = 2000.0
				broke.emit(o)
			elif o.zone != "":
				if hero["playing"] and hr.intersects(obs_rect(o)):
					zone_touched.emit(o)
			elif hero["collide"] and hr.intersects(obs_rect(o)):
				if hero["smash"] and o.flat:
					pass
				elif hero["smash"]:
					o.dead = true
					o.vx = 520.0
					o.vy = -700.0
					smashed.emit(o)
				else:
					hit.emit(o)
		i -= 1


func _update_items(delta: float, sp: float, hero: Dictionary) -> void:
	var hc: Vector2 = hero["center"]
	var i := items.size() - 1
	while i >= 0:
		var it: Item = items[i]
		var got := false
		if it.scatter:
			it.arm -= delta
			it.ttl -= delta
			it.x += (it.vx - sp) * delta
			it.gvy += 1500.0 * delta
			it.y += it.gvy * delta
			if it.y >= GROUND_Y - 30.0:
				it.y = GROUND_Y - 30.0
				it.gvy = -absf(it.gvy) * 0.45
				it.vx *= 0.8
			it.node.position = Vector2(it.x, it.y)
			it.node.modulate.a = 1.0 if it.ttl > 1.0 else (0.35 + 0.65 * absf(sin(time * 24.0)))
			if it.arm <= 0.0 and hero["playing"] and Vector2(it.x, it.y).distance_to(hc) < 70.0:
				got = true
				item_taken.emit(it)
			if got or it.ttl <= 0.0 or it.x < -120.0:
				_pool.release(it.key, it.node)
				items.remove_at(i)
			i -= 1
			continue
		it.x -= sp * delta
		if it.vy > 0.0:
			it.y += it.vy * delta
			if it.y >= it.ty:
				it.y = it.ty
				it.vy = 0.0
		if hero["smash"] and absf(it.x - hc.x) < 380.0 and it.kind != K_STAR and it.kind != K_BUCKET:
			# ima: puxa os itens para o heroi
			it.x = move_toward(it.x, hc.x, 520.0 * delta)
			it.y = move_toward(it.y, hc.y, 520.0 * delta)
		var bob := sin(time * 6.0 + it.phase) * 5.0
		it.node.position = Vector2(it.x, it.y + bob)
		if it.kind == K_STAR or it.kind == K_BUCKET:
			it.node.rotation = sin(time * 4.0) * 0.25
			var sc := 1.0 + 0.1 * sin(time * 8.0)
			it.node.scale = Vector2(sc, sc)
		if hero["playing"] and Vector2(it.x, it.y).distance_to(hc) < (112.0 if it.kind == K_BUCKET else 66.0):
			got = true
			item_taken.emit(it)
		elif hero["playing"] and it.kind == K_APPLE and hero.has("pet_center") and Vector2(it.x, it.y).distance_to(hero["pet_center"]) < 70.0:
			got = true
			item_taken.emit(it)
		if got or it.x < -120.0:
			_pool.release(it.key, it.node)
			items.remove_at(i)
		i -= 1
