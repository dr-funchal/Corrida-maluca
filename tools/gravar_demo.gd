extends Node
## So para gravar o video de demonstracao: tira a musica (ela entra na montagem), anota quando
## cada fala toca e, no menu, passeia pelos jogadores.
## Uso: godot --path . --write-movie x.avi --fixed-fps 30 --quit-after N -- --autotest --immortal --gravar [--sem-modo] [--sem-voz]

var main: Node
var _f := 0
var _last := ""
var _k := 0.0


func _ready() -> void:
	Sound.set_music_on(false)
	if "--sem-voz" in OS.get_cmdline_user_args():
		Sound.voice_on = false
		Sound._voice.stop()
	if "--sem-modo" in OS.get_cmdline_user_args():
		main.mid_st = 2
		main.late_done = true
		main.surpresa.done = true


func _process(_d: float) -> void:
	_f += 1
	var v: AudioStreamPlayer = Sound._voice
	var now := v.stream.resource_path.get_file() if v.playing and v.stream != null else ""
	if now != _last and now != "":
		print("FALA %.2f %s %.2f" % [_f / 30.0, now, v.stream.get_length()])
	_last = now
	var args := OS.get_cmdline_user_args()
	if _f > 36 and _f % 27 == 0:
		if "--screen=menu" in args and main.menu.sel < 3:
			main.menu.sel += 1
			Sound.play("blip")
		elif "--screen=wardrobe" in args:
			main.wardrobe._move(main.wardrobe.sel + 1)
	if "--tricks" in args:
		_tricks()


## Um caixote na hora do pisao e uma parede na hora da arrancada.
func _tricks() -> void:
	main.director.hold = true
	var k := fmod(main.t, 6.0)
	if k > 1.0 and _k <= 1.0:
		main.director._add_ground("caixote", main.HERO_X + main.speed * (3.27 - k))
	if k > 3.6 and _k <= 3.6:
		main.director._add_ground("parede_biscoito", main.HERO_X + main.speed * (4.75 - k) + 130.0)
	_k = k
