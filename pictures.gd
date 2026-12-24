extends RefCounted
## Obstaculos com imagem 3D (cenarios/<id>.png), feitas por tools/cenarios3d.
## BASE: distancia, em px, da borda de baixo da imagem ate o chao (o normal e 14).
## CENTERED: imagens que giram ou caem, desenhadas pelo centro.

const BASE := {"caixote": 5.0, "parede_gelo": 5.0, "parede_biscoito": 5.0, "rock": 5.0, "mushroom": 5.0, "log": 5.0, "fardo": 5.0, "cactus": 5.0, "rock_sand": 5.0, "vaso": 5.0, "caveira": 5.0, "snowman": 5.0, "rock_ice": 5.0, "presentes": 5.0, "treno_neve": 5.0, "lollipop": 5.0, "cupcake": 5.0, "gelatina": 5.0, "rosquinha": 5.0, "alien": 5.0, "rock_moon": 5.0, "crystal": 5.0, "robo": 5.0, "river": 40.0, "wax": 24.0, "lago": 36.0, "barril": 5.0, "bautesouro": 5.0, "ancora": 5.0, "balas": 5.0, "carangueijo": 5.0, "ostra": 5.0, "coral": 5.0, "ourico_mar": 5.0, "eremita": 5.0, "tronco": 5.0, "ovo": 5.0, "ninho": 5.0, "pedralava": 5.0, "planta": 5.0, "pedrarolante": 5.0, "coluna": 5.0, "vaso_antigo": 5.0, "cobra": 5.0, "tocha": 5.0,
	"banca": 5.0, "pipoca": 5.0, "hidrante": 5.0, "cone": 5.0, "motoboy": 5.0, "onibus": 5.0, "tambor": 5.0, "acaraje": 5.0, "coco": 5.0, "mesinha": 5.0, "baguetes": 5.0, "tonel": 5.0, "coluna_caida": 5.0, "anfora": 5.0, "pizza_carro": 5.0}
const CENTERED := ["firework", "coruja", "morcego", "papagaio_voa", "aguaviva", "ptero_voa", "morcego_voa",
	"pombo", "drone", "gaivota", "balao_paris", "andorinha", "pombo_2", "drone_2", "gaivota_2", "balao_paris_2", "andorinha_2"]
const IDS := ["caixote", "parede_gelo", "parede_biscoito", "rock", "mushroom", "log", "fardo", "cactus", "rock_sand", "vaso", "caveira", "snowman", "rock_ice", "presentes", "treno_neve", "lollipop", "cupcake", "gelatina", "rosquinha", "alien", "rock_moon", "crystal", "robo", "burger", "soda", "pizza", "pudding", "croc", "jaguar", "anaconda", "frog", "river",
	"panda", "bao", "lion", "lantern", "firework", "hat", "pumpkin", "teacup", "lamp",
	"clock", "candle", "teapot", "rose", "wax", "bau", "mao", "caixa",
	"ourico", "treno", "pinguins", "coruja", "lago", "fliperama", "triciclo", "poste", "morcego",
	"barril", "bautesouro", "ancora", "balas", "carangueijo", "ostra", "coral", "ourico_mar", "eremita", "tronco", "ovo", "ninho", "pedralava", "planta", "pedrarolante", "coluna", "vaso_antigo", "cobra", "tocha", "papagaio_voa", "aguaviva", "ptero_voa", "morcego_voa",
	"banca", "pipoca", "hidrante", "cone", "motoboy", "onibus", "tambor", "acaraje", "coco", "mesinha", "baguetes", "tonel", "coluna_caida", "anfora", "pizza_carro", "pombo", "drone", "gaivota", "balao_paris", "andorinha", "pombo_2", "drone_2", "gaivota_2", "balao_paris_2", "andorinha_2"]

static var _tex: Dictionary = {}


static func has(kind: String) -> bool:
	return kind in IDS and ResourceLoader.exists("res://cenarios/%s.png" % kind)


static func obstacle(c: CanvasItem, kind: String) -> void:
	if not _tex.has(kind):
		_tex[kind] = load("res://cenarios/%s.png" % kind)
	var t: Texture2D = _tex[kind]
	var size := t.get_size()
	if kind in CENTERED:
		c.draw_texture(t, -size * 0.5)
		return
	if not BASE.has(kind):
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.17))
		c.draw_circle(Vector2.ZERO, size.x * 0.36, Color(0, 0, 0, 0.2))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	c.draw_texture(t, Vector2(-size.x * 0.5, BASE.get(kind, 14.0) - size.y))
