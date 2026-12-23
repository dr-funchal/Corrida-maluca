extends RefCounted
## Obstaculos com imagem 3D (cenarios/<id>.png), feitas por tools/cenarios3d.
## BASE: distancia, em px, da borda de baixo da imagem ate o chao (o normal e 14).
## CENTERED: imagens que giram ou caem, desenhadas pelo centro.

const BASE := {"river": 40.0, "wax": 24.0, "lago": 36.0, "barril": 5.0, "bautesouro": 5.0, "ancora": 5.0, "balas": 5.0, "carangueijo": 5.0, "ostra": 5.0, "coral": 5.0, "ourico_mar": 5.0, "eremita": 5.0, "tronco": 5.0, "ovo": 5.0, "ninho": 5.0, "pedralava": 5.0, "planta": 5.0, "pedrarolante": 5.0, "coluna": 5.0, "vaso_antigo": 5.0, "cobra": 5.0, "tocha": 5.0}
const CENTERED := ["firework", "coruja", "morcego", "papagaio_voa", "aguaviva", "ptero_voa", "morcego_voa"]
const IDS := ["burger", "soda", "pizza", "pudding", "croc", "jaguar", "anaconda", "frog", "river",
	"panda", "bao", "lion", "lantern", "firework", "hat", "pumpkin", "teacup", "lamp",
	"clock", "candle", "teapot", "rose", "wax", "bau", "mao", "caixa",
	"ourico", "treno", "pinguins", "coruja", "lago", "fliperama", "triciclo", "poste", "morcego",
	"barril", "bautesouro", "ancora", "balas", "carangueijo", "ostra", "coral", "ourico_mar", "eremita", "tronco", "ovo", "ninho", "pedralava", "planta", "pedrarolante", "coluna", "vaso_antigo", "cobra", "tocha", "papagaio_voa", "aguaviva", "ptero_voa", "morcego_voa"]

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
