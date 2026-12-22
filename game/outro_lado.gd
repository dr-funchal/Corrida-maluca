extends Node2D
## Cidade do Outro Lado: o Rei Chuvisco (monstro de televisoes) que surge atras das casas depois do portal
## e o chuvisco que passa devagar pela tela quando ele ruge. Sem piscar: so desliza e fica bem transparente.

const EVERY := 9.0       # tempo entre os rugidos (s)
const ROAR := 2.2        # duracao do rugido (s)

signal roared

var on := false          # true = do outro lado do portal
var roar := 0.0          # forca do rugido, 0 a 1: puxa o heroi e a corrida acelera
var king: Sprite2D       # o mundo poe atras das lojas
var _t := 0.0
var _show := 0.0
var _noise: Sprite2D
var _off := Vector2.ZERO


func setup() -> void:
	king = Sprite2D.new()
	king.visible = false
	_noise = Sprite2D.new()
	_noise.centered = false
	_noise.position = Vector2(-60, -60)
	_noise.scale = Vector2(4, 4)
	_noise.region_enabled = true
	_noise.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_noise.texture = _static()
	_noise.visible = false
	add_child(_noise)


func set_on(v: bool) -> void:
	on = v
	_t = 0.0
	_show = 0.0
	roar = 0.0
	king.visible = v
	_noise.visible = false
	if v and king.texture == null:
		king.texture = load("res://cenarios/chuvisco.png")


func _static() -> Texture2D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	var im := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var v := rng.randf()
			im.set_pixel(x, y, Color(0.85, 0.75, 1.0, v * v * (1.0 if y % 4 < 2 else 0.45)))
	return ImageTexture.create_from_image(im)


func tick(delta: float) -> void:
	if not on:
		return
	_t += delta
	_show = move_toward(_show, 1.0, delta * 0.6)
	var c := fmod(_t, EVERY)
	var roaring := c > EVERY - ROAR
	if roaring and roar == 0.0:
		roared.emit()
	roar = move_toward(roar, 1.0 if roaring else 0.0, delta * 2.0)
	var e := 1.0 - pow(1.0 - _show, 3.0)
	king.position = Vector2(900.0 + sin(_t * 0.5) * 90.0, lerpf(800.0, 330.0, e) + sin(_t * 1.7) * 8.0)
	king.rotation = sin(_t * 0.9) * 0.03 + sin(_t * 24.0) * 0.012 * roar
	king.scale = Vector2.ONE * (1.0 + 0.10 * roar)
	_noise.visible = roar > 0.0
	if _noise.visible:
		_noise.modulate.a = 0.22 * roar
		_off = (_off + Vector2(23.0, 61.0) * delta).posmod(128.0)
		_noise.region_rect = Rect2(_off, Vector2(350, 210))
