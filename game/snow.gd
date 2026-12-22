extends Node2D
## Neve do Reino do Inverno: duas camadas de flocos que se repetem e, na nevasca, um veu branco.
## As texturas sao feitas uma vez so; depois so deslizam (leve para o Fire TV).

const TILE := 512

var gust_on := false     # nevasca ligada (o main controla a hora)
var gust := 0.0          # forca atual, 0 a 1
var _layers: Array = []
var _veil: ColorRect
var _off := [Vector2.ZERO, Vector2.ZERO]


func setup() -> void:
	_veil = ColorRect.new()
	_veil.position = Vector2(-60, -60)
	_veil.size = Vector2(1400, 840)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	for k in 2:
		var s := Sprite2D.new()
		s.centered = false
		s.position = Vector2(-60, -60)
		s.region_enabled = true
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.texture = _flakes(46 if k == 0 else 26, 2.2 if k == 0 else 4.2, k + 5)
		add_child(s)
		_layers.append(s)
	set_on(false)


func set_on(on: bool) -> void:
	visible = on
	gust = 0.0
	gust_on = false


func _flakes(n: int, r: float, seed_v: int) -> Texture2D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var im := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	im.fill(Color(1, 1, 1, 0))
	for i in n:
		var c := Vector2(rng.randf_range(8.0, TILE - 8.0), rng.randf_range(8.0, TILE - 8.0))
		var q := r * rng.randf_range(0.6, 1.3)
		for y in range(int(c.y - q - 1.0), int(c.y + q + 2.0)):
			for x in range(int(c.x - q - 1.0), int(c.x + q + 2.0)):
				im.set_pixel(x, y, Color(1, 1, 1, clampf(q + 0.5 - Vector2(x, y).distance_to(c), 0.0, 1.0) * 0.9))
	return ImageTexture.create_from_image(im)


func tick(delta: float, speed: float) -> void:
	if not visible:
		return
	gust = move_toward(gust, 1.0 if gust_on else 0.0, delta * 1.2)
	_veil.color = Color(0.86, 0.92, 1.0, 0.24 * gust)
	for k in 2:
		var v := Vector2(speed * (0.35 + 0.35 * k) + gust * (500.0 + 350.0 * k), -(70.0 + 60.0 * k) - 120.0 * gust)
		_off[k] = (_off[k] + v * delta).posmod(float(TILE))
		_layers[k].region_rect = Rect2(_off[k], Vector2(1400, 840))
