extends Node2D
## Escuridao da Mansao do Susto: tudo escuro, menos o feixe da lanterna do heroi.
## A mascara e uma textura pequena feita uma vez so (leve para o Fire TV).

const SIZE := Vector2i(232, 124)
const ZOOM := 9.0
const LAMP := Vector2(100, 60)        # onde a lanterna fica dentro da mascara
const DARK := 0.86

var level := 1.0                      # 1 lanterna normal; 0 tudo aceso (relampago); 2 apagada
var _black: Sprite2D
var _full: ColorRect


func setup() -> void:
	var im := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y in SIZE.y:
		for x in SIZE.x:
			var p := Vector2(x, y) - LAMP
			var halo := 1.0 - smoothstep(10.0, 27.0, p.length())          # luz em volta do heroi
			var half := 9.0 + maxf(p.x, 0.0) * 0.17                       # o feixe abre para a direita
			var beam := (1.0 - smoothstep(half * 0.65, half * 1.35, absf(p.y - 2.0))) * smoothstep(-2.0, 8.0, p.x) * (1.0 - 0.25 * smoothstep(60.0, 110.0, p.x))
			im.set_pixel(x, y, Color(0.02, 0.01, 0.07, DARK * (1.0 - maxf(halo, beam))))
	_black = Sprite2D.new()
	_black.texture = ImageTexture.create_from_image(im)
	_black.centered = false
	_black.offset = -Vector2(LAMP)
	_black.scale = Vector2(ZOOM, ZOOM)
	add_child(_black)
	_full = ColorRect.new()
	_full.position = Vector2(-60, -60)
	_full.size = Vector2(1400, 840)
	_full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_full)
	follow(Vector2(270, 510))
	set_on(false)


func set_on(on: bool) -> void:
	visible = on
	set_level(1.0)


func set_level(v: float) -> void:
	level = v
	_black.modulate.a = clampf(v, 0.0, 1.0)
	_full.color = Color(0.01, 0.0, 0.04, clampf(v - 1.0, 0.0, 1.0) * 0.93)


func follow(p: Vector2) -> void:
	_black.position = p
