extends Node2D
## Mundo do jogo: ceu, sol e lua, estrelas, colinas com paralaxe, nuvens, chao, ciclo de dia e
## noite e os "andares" onde ficam obstaculos, itens, heroi e efeitos.
## Tudo e desenhado uma vez (Shape) e depois so movido.

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Biomes = preload("res://data/biomes.gd")
const Snow = preload("res://game/snow.gd")
const Dark = preload("res://game/dark.gd")
const OtherSide = preload("res://game/outro_lado.gd")

const W := 1280.0
const GROUND_Y := 596.0
const HERO_X := 270.0
const DAY_LEN := 120.0

## cenarios com imagens 3D em cenarios/<nome>_{longe,meio,chao}.png (feitas por tools/cenarios3d);
## os outros usam o desenho de art.gd
const SCENES := {0: "f_campo", 1: "f_deserto", 2: "f_neve", 3: "f_doces", 4: "f_espaco", 5: "restaurante", 6: "amazonia", 7: "china", 8: "reino", 9: "franca", 10: "mansao", 11: "inverno", 12: "cidade",
	13: "piratas", 14: "mar", 15: "dinos", 16: "templo",
	17: "centro", 18: "paulista", 19: "salvador", 20: "paris", 21: "roma"}
const LAYER_BOTTOM := [580.0, 660.0, 724.0]   # borda de baixo de cada faixa na tela

var biome := 0
var cycle := 0.13        # ponto do dia (0..1); 0.13 = manha
var night := 0.0         # 0 dia .. 1 noite
var scroll := 0.0
var _far_rate := 0.07    # quanto as faixas 3D andam em relacao ao chao
var _mid_rate := 0.25

var obs_root: Node2D
var item_root: Node2D
var hero_root: Node2D
var fx_root: Node2D
var snow: Snow           # neve caindo e nevasca (Reino do Inverno)
var other: OtherSide     # depois do portal (Cidade do Outro Lado)
var dark: Dark           # escuridao com lanterna (Mansao do Susto)
var shadow: Node2D

var _bg: Node2D
var _sky: Node2D
var _stars: Node2D
var _sun: Node2D
var _sun_rays: Node2D
var _moon: Node2D
var _far: Array = []
var _mid: Array = []
var _ground: Array = []
var _clouds: Array = []
var _layers: Array = []      # faixas 3D: longe, meio, chao
var _cloud_pics: Array = []
var _ghost: Sprite2D
var _other_tex: Texture2D
var storm := 0.0         # tempestade de areia: 0 nada .. 1 forte (vai ate o alvo aos poucos)
var storm_on := false
var _storm: Node2D
var _wind: Array = []


func _shape(parent: Node, painter: Callable, pos: Vector2 = Vector2.ZERO) -> ShapeS:
	var s: ShapeS = ShapeS.new()
	s.painter = painter
	s.position = pos
	parent.add_child(s)
	return s


func setup() -> void:
	_bg = Node2D.new()
	add_child(_bg)
	_sky = _shape(_bg, func(c: CanvasItem) -> void: Art.sky(c))
	_stars = _shape(_bg, func(c: CanvasItem) -> void: Art.stars(c))
	_stars.modulate.a = 0.0
	_sun = _shape(_bg, func(c: CanvasItem) -> void: Art.sun(c), Vector2(1070, 120))
	_sun_rays = _shape(_sun, func(c: CanvasItem) -> void: Art.sun_rays(c))
	_moon = _shape(_bg, func(c: CanvasItem) -> void: Art.moon(c), Vector2(-400, 800))
	for i in 2:
		_far.append(_shape(_bg, func(c: CanvasItem) -> void: Art.far_hills(c), Vector2(i * W, 0)))
	for i in 5:
		var cl := _shape(_bg, func(c: CanvasItem) -> void: Art.cloud(c), Vector2(randf() * W, randf_range(50.0, 250.0)))
		var s := randf_range(0.7, 1.3)
		cl.scale = Vector2(s, s)
		_clouds.append(cl)
		var pic := Sprite2D.new()
		cl.add_child(pic)
		_cloud_pics.append(pic)
	_layers.append(_strip(0))
	other = OtherSide.new()
	other.setup()
	_bg.add_child(other.king)
	for i in 2:
		_mid.append(_shape(_bg, func(c: CanvasItem) -> void: Art.mid_hills(c), Vector2(i * W, 0)))
	_layers.append(_strip(1))
	_ghost = Sprite2D.new()      # so aparece no clarao do trovao, pendurada no teto
	_ghost.position = Vector2(900, 150)
	_ghost.scale = Vector2(0.62, 0.62)
	_ghost.modulate = Color(0.34, 0.30, 0.46)
	_ghost.visible = false
	_bg.add_child(_ghost)
	_layers.append(_strip(2))
	for i in 2:
		_ground.append(_shape(_bg, func(c: CanvasItem) -> void: Art.ground(c), Vector2(i * W, GROUND_Y)))
	obs_root = Node2D.new()
	add_child(obs_root)
	item_root = Node2D.new()
	add_child(item_root)
	shadow = _shape(self, func(c: CanvasItem) -> void: Art.shadow(c), Vector2(HERO_X, GROUND_Y + 4.0))
	hero_root = Node2D.new()
	add_child(hero_root)
	_storm = Node2D.new()
	add_child(_storm)
	_shape(_storm, func(c: CanvasItem) -> void: Art.sand_veil(c))
	for i in 2:
		_wind.append(_shape(_storm, func(c: CanvasItem) -> void: Art.sand_wind(c), Vector2(i * W, 0)))
	_storm.visible = false
	snow = Snow.new()
	add_child(snow)
	snow.setup()
	add_child(other)
	dark = Dark.new()
	add_child(dark)
	dark.setup()
	fx_root = Node2D.new()
	add_child(fx_root)


## Faixa de imagem que se repete na horizontal sem emenda.
func _strip(i: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.region_enabled = true
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.visible = false
	_bg.add_child(s)
	return s


func _set_pictures() -> void:
	var id: String = SCENES.get(biome, "")
	if id != "" and not ResourceLoader.exists("res://cenarios/%s_longe.png" % id):
		id = ""
	var full := id != "" and ResourceLoader.exists("res://cenarios/%s_chao.png" % id)   # sem chao pintado: usa o do codigo
	for i in 3:
		var has := id != "" and (i == 0 or full or (i == 1 and ResourceLoader.exists("res://cenarios/%s_meio.png" % id)))
		_layers[i].visible = has
		_layers[i].texture = load("res://cenarios/%s_%s.png" % [id, ["longe", "meio", "chao"][i]]) if has else null
		if has:
			_layers[i].position.y = LAYER_BOTTOM[i] - _layers[i].texture.get_height()
	_layers[0].modulate = Color(1, 1, 1, 0.74) if biome >= Biomes.PIRATES or biome < 5 else Color.WHITE   # mais suave: os obstaculos aparecem
	if id != "" and not full:
		for i in 2:   # sem chao pintado: as duas faixas encostam no chao do codigo
			if _layers[i].texture != null:
				_layers[i].position.y = GROUND_Y + 6.0 - _layers[i].texture.get_height()
	_far_rate = 0.07 if full else 0.18
	_mid_rate = 0.25 if full else 0.55
	for n in _far + _mid:
		n.visible = id == ""
	for n in _ground:
		n.visible = not full
	for i in _clouds.size():
		_clouds[i].self_modulate.a = 1.0 if id == "" else 0.0
		_cloud_pics[i].texture = load("res://cenarios/nuvem.png") if id != "" and biome > 4 else null


## Troca o cenario (0 Campo, 1 Deserto, 2 Neve, 3 Doces, 4 Espaco) e avisa por Events.
func set_biome(i: int) -> void:
	biome = i % Biomes.count()
	Art.set_biome(biome)
	_sky.queue_redraw()
	for n in _far:
		n.queue_redraw()
	for n in _mid:
		n.queue_redraw()
	for n in _ground:
		n.queue_redraw()
	_set_pictures()
	Events.biome_changed.emit(biome)
	dark.set_on(biome == Biomes.MANSION)
	_ghost.texture = load("res://cenarios/susto_2.png") if biome == Biomes.MANSION and ResourceLoader.exists("res://cenarios/susto_2.png") else null
	var own := biome in Biomes.OWN_LIGHT or biome >= Biomes.PIRATES
	_sun.visible = biome > 4 and not own   # os cenarios 0 a 4 ja tem o proprio ceu
	_moon.visible = not own
	_stars.visible = not own
	snow.set_on(biome == Biomes.WINTER)
	other.set_on(false)
	_layers[1].modulate = Color.WHITE
	_layers[2].modulate = Color.WHITE
	_other_tex = load("res://cenarios/outro_longe.png") if biome == Biomes.CITY else null   # pronta antes do portal
	var cc: Color = Art.pal["cloud"]
	for cl in _clouds:
		cl.visible = biome != 4 and not own
		cl.modulate = cc


## Fuga do gigante: a camera recua 'dx' px; o fundo e os efeitos de tela cheia ficam no lugar.
func set_cam(dx: float) -> void:
	position.x += dx
	for n in [_bg, _storm, snow, other]:
		n.position.x = -dx


## Atravessou o portal: a mesma cidade vira o Outro Lado, com o Rei Chuvisco ao fundo.
func cross_portal() -> void:
	_layers[0].texture = _other_tex
	_layers[1].modulate = Color(0.95, 0.62, 1.0)
	_layers[2].modulate = Color(0.92, 0.72, 1.0)
	other.set_on(true)


## Anda o cenario na velocidade 'speed' e atualiza o dia e a noite.
func update(delta: float, speed: float) -> void:
	scroll += speed * delta
	var fo := fmod(scroll * 0.07, W)
	var mo := fmod(scroll * 0.25, W)
	var go := fmod(scroll, W)
	for i in 2:
		_far[i].position.x = float(i) * W - fo
		_mid[i].position.x = float(i) * W - mo
		_ground[i].position.x = float(i) * W - go
	for i in 3:
		if _layers[i].texture != null:
			# volta ao comeco na largura da propria imagem (nem todas tem 1280), senao o fundo salta
			var off := fmod(scroll * [_far_rate, _mid_rate, 1.0][i], float(_layers[i].texture.get_width()))
			_layers[i].region_rect = Rect2(off, 0, W, _layers[i].texture.get_height())
	for cl in _clouds:
		cl.position.x -= (14.0 + speed * 0.04) * delta
		if cl.position.x < -160.0:
			cl.position.x = W + 160.0
			cl.position.y = randf_range(50.0, 250.0)
	if biome == Biomes.MANSION:
		if dark.level >= 0.75:
			_ghost.visible = false
			_ghost.position.x = 640.0 + fmod(scroll, 420.0)
		elif dark.level < 0.7:
			_ghost.visible = true
	else:
		_ghost.visible = false
	snow.tick(delta, speed)
	other.tick(delta)
	storm = move_toward(storm, 1.0 if storm_on else 0.0, delta * 0.8)
	_storm.visible = storm > 0.0
	if storm > 0.0:
		_storm.modulate.a = storm
		var wo := fmod(scroll * 1.9, W)
		for i in 2:
			_wind[i].position.x = float(i) * W - wo
	_sun_rays.rotation += delta * 0.25
	# ciclo de dia e noite
	cycle += delta / DAY_LEN
	var a := cycle * TAU
	var day := sin(a)
	_sun.position = Vector2(640.0 - cos(a) * 560.0, 590.0 - day * 480.0)
	_moon.position = Vector2(640.0 + cos(a) * 560.0, 590.0 + day * 480.0)
	night = clampf((0.05 - day) / 0.4, 0.0, 1.0)
	if biome == 4:
		night = maxf(night, 0.9)
	_stars.modulate.a = clampf(night * 1.3 - 0.15, 0.0, 1.0)
	var dusk := clampf(1.0 - absf(day) / 0.3, 0.0, 1.0)
	var tint := Color.WHITE.lerp(Color(1.0, 0.78, 0.62), dusk * 0.55)
	var nm := night * (0.5 if biome == 4 else 0.85)
	if biome >= Biomes.PIRATES:   # Expedicao: a imagem ja e de dia
		tint = Color.WHITE
		nm = 0.0
		night = 0.0
	elif biome in Biomes.OWN_LIGHT:   # a luz nao muda com a hora; o fundo mais escuro destaca os obstaculos
		tint = Color(0.62, 0.60, 0.78) if biome == Biomes.MANSION else (Color(0.62, 0.62, 0.74) if biome == Biomes.CITY else Color(0.80, 0.82, 0.94))
		nm = 0.0
		night = 0.0
	_bg.modulate = tint.lerp(Color(0.50, 0.55, 0.88), nm)
	obs_root.modulate = Color.WHITE.lerp(Color(0.78, 0.82, 1.0), night * 0.7)
