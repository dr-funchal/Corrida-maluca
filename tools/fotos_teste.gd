extends Node
## So para testes: tira uma foto da tela a cada 'every' segundos de jogo e monta folhas 3x3.
## Uso: godot --path . --fixed-fps 60 --disable-vsync -- --autotest --immortal --shots=/pasta/nome:1.5:18

var path := ""
var every := 1.0
var total := 9
var _t := 0.0
var _skip := 0            # fotos puladas no comeco
var _n := 0
var _sheet: Image


func _process(delta: float) -> void:
	_t += delta
	if _t < every:
		return
	_t = 0.0
	if _skip > 0:
		_skip -= 1
		return
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if total == 1:            # uma foto so: tamanho original
		im.save_jpg("%s_0.jpg" % path, 0.92)
		get_tree().quit()
		return
	im.resize(640, 360)
	if _n % 9 == 0:
		_sheet = Image.create(1920, 1080, false, Image.FORMAT_RGB8)
	_sheet.blit_rect(im, Rect2i(0, 0, 640, 360), Vector2i((_n % 3) * 640, ((_n % 9) / 3) * 360))
	_n += 1
	if _n % 9 == 0 or _n >= total:
		_sheet.save_jpg("%s_%d.jpg" % [path, (_n - 1) / 9], 0.85)
	if _n >= total:
		get_tree().quit()
