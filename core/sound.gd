extends Node
## Som do jogo (autoload "Sound"): efeitos sintetizados, musica por cenario com transicao
## suave e interruptor de musica. Reage aos sinais de Events.

const RATE := 22050            # taxa das musicas pre-geradas (audio/musica_N.wav)
const SFX_RATE := 16000        # taxa dos efeitos sintetizados
const MUSIC_DB := -12.0
## ganho por faixa (dB): 0 Campo, 1 Deserto, 2 Neve, 3 Doces, 4 Espaco, 5 Superpoder,
##   6 Restaurante, 7 Amazonia, 8 China Antiga, 9 Reino Magico, 10 Franca Encantada, 11 Final, 12 Mansao do Susto, 13 Reino do Inverno, 14 Cidade do Outro Lado
const MUSIC_GAIN := [0.0, 2.0, 4.5, 3.0, 3.5, 0.0, 2.0, 2.5, 3.0, 3.5, 2.5, 2.5, 3.5, 3.0, 3.0]
const SUPER_TRACK := 5
const ENDING_TRACK := 11
const Players = preload("res://data/players.gd")
const Tremor = preload("res://core/tremor.gd")

var music_on := true
var voice_on := true
var _voice: AudioStreamPlayer
var _voice_cache: Dictionary = {}
var _last_say := -10.0
var _bus := -1
var _duck_tw: Tween
var sfx: Dictionary = {}
var _players: Array = []
var _next := 0
var _music: AudioStreamPlayer
var _tracks: Array = []
var _cur := -1
var _pos := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _fast := false         # reta final: musica mais rapida
var _warp := false         # do outro lado do portal a musica fica mais grave
var _tw: Tween
var _biome := 0
var _star := false


func _ready() -> void:
	Tremor.setup()
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_on = bool(Save.get_setting("music", true))
	voice_on = bool(Save.get_setting("voice", true))
	_build_sfx()
	for n in ["grito", "trovao", "porta", "vento", "portal", "chuvisco"]:   # Mansao, nevasca e portal (tools/gerar_sustos.py)
		sfx[n] = load("res://audio/susto_%s.wav" % n)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_players.append(p)
	# a musica tem um canal proprio para baixar o volume enquanto alguem fala
	AudioServer.add_bus()
	_bus = AudioServer.bus_count - 1
	AudioServer.set_bus_name(_bus, "Musica")
	AudioServer.set_bus_send(_bus, "Master")
	_music = AudioStreamPlayer.new()
	_music.volume_db = MUSIC_DB
	_music.bus = "Musica"
	add_child(_music)
	_voice = AudioStreamPlayer.new()
	_voice.volume_db = -1.0
	add_child(_voice)
	for i in MUSIC_GAIN.size():
		# o loop e configurado na importacao (audio/*.wav.import: loop_mode=2)
		_tracks.append(load("res://audio/musica_%d.wav" % i))
	_connect_events()


func _connect_events() -> void:
	var e := Events
	e.run_started.connect(func(p: int) -> void: play("start"); say("start", p, true))
	e.run_ended.connect(_on_run_end)
	e.biome_changed.connect(_on_biome)
	e.phase_changed.connect(func(_ph: int, _b: int) -> void: play("phase"))
	e.apple_collected.connect(func(combo: int) -> void: play("apple%d" % clampi(combo, 1, 4)))
	e.combo_changed.connect(func(m: int) -> void: if m > 1: play("combo"))
	e.heart_collected.connect(func() -> void: play("heart"))
	e.shield_collected.connect(func() -> void: play("shield"))
	e.shield_broken.connect(func() -> void: play("smash"))
	e.star_started.connect(_on_star_start)
	e.star_ended.connect(_on_star_end)
	e.hit_taken.connect(func(_l: int) -> void: play("hit"))
	e.obstacle_smashed.connect(func() -> void: play("smash"))
	e.hero_jumped.connect(func() -> void: play("jump"))
	e.hero_landed.connect(func() -> void: play("land"))
	e.bird_spawned.connect(_on_bird)
	e.low_life_beat.connect(func() -> void: play("beat"))
	e.sticker_unlocked.connect(func(_id: String, _p: int) -> void: play("sticker"); say("sticker"))
	e.quest_completed.connect(func(_p: int) -> void: play("record"); say("quest", -1, true))
	e.boss_started.connect(func(_b: int) -> void: play("screech"); say("boss", -1, true))
	e.boss_defeated.connect(func() -> void: play("record"); say("bossdown", -1, true))
	e.rain_started.connect(func() -> void: play("phase"); say("rain"))
	e.helper_gained.connect(func(_k: String) -> void: play("shield"))
	e.helper_lost.connect(func(_k: String) -> void: play("smash"))
	e.boss_hit.connect(func(_hp: int) -> void: play("star"))
	e.boss_challenge.connect(func(k: String) -> void: say("ch_" + k, -1, true))
	e.challenge_missed.connect(func() -> void: play("powerdown"); say("miss"))
	e.phase_cleared.connect(func(_p: int) -> void: play("record"); say("clear", -1, true))
	e.game_won.connect(func(_p: int) -> void: play("record"); say("win", -1, true))
	e.final_stretch.connect(_on_stretch)
	e.apples_lost.connect(func(_n: int) -> void: play("hit"))


## Reta final da fase: a musica acelera.
func _on_stretch(on: bool) -> void:
	_fast = on
	_set_pitch()
	if on:
		say("final")


func _on_run_end(s: Dictionary) -> void:
	_on_stretch(false)
	warp(false)
	if bool(s.get("won", false)):
		_star = false
		return   # o final do jogo tem a festa propria
	var rec: bool = s.get("new_record", false)
	play("record" if rec else "over")
	var who: int = s.get("player", Progress.player)
	if int(s.get("phase", 1)) > 0:
		get_tree().create_timer(0.9).timeout.connect(func() -> void: say("record" if rec else "over", who, true))
	if _star:
		_star = false
		music(_biome)


func _on_biome(b: int) -> void:
	# a faixa 5 e a do superpoder e a 11 a do final: os cenarios pulam essas duas
	warp(false)
	_biome = b if b < SUPER_TRACK else (b + 1 if b + 1 < ENDING_TRACK else b + 2)
	if b >= 13:   # a Expedicao reaproveita musicas
		_biome = {13: 1, 14: 9, 15: 7, 16: 8, 17: 6, 18: 4, 19: 3, 20: 8, 21: 7}[b]
	if not _star:
		music(_biome)


## Outro Lado: a musica do cenario toca mais lenta e grave (a do superpoder continua normal).
func warp(on: bool) -> void:
	_warp = on
	_set_pitch()


func _set_pitch() -> void:
	_music.pitch_scale = (1.14 if _fast else 1.0) * (0.84 if _warp and _cur != SUPER_TRACK else 1.0)


func _on_star_start() -> void:
	_star = true
	say("super")
	play("star")
	play("power")
	music(SUPER_TRACK)


func _on_star_end() -> void:
	_star = false
	play("powerdown")
	music(_biome)


func _on_bird(kind: String) -> void:
	match kind:
		"eagle":
			play("screech")
		"sparrow", "parrot":
			play("tweet")
		"diver":
			play("whistle")
		"swift":
			play("zip")


func set_music_on(on: bool) -> void:
	music_on = on
	_music.stream_paused = not on


## Fala uma frase (voz/<chave>[_<prefixo>].wav). player >= 0 usa a frase com o nome da pessoa.
## 'force' interrompe a fala atual; as demais respeitam um intervalo para nao encher de voz.
func say(key: String, player: int = -1, force: bool = false) -> void:
	if not voice_on:
		return
	var fname := key
	if key in ["start", "record", "over"]:
		if player < 0:
			return
		fname = "%s_%s" % [key, Players.LIST[player]["prefix"]]
	var now := Time.get_ticks_msec() / 1000.0
	if not force and (_voice.playing or now - _last_say < 3.0):
		return
	var st: AudioStream = _voice_cache.get(fname)
	if st == null:
		var path := "res://voz/%s.wav" % fname
		if not ResourceLoader.exists(path):
			return
		st = load(path)
		_voice_cache[fname] = st
	_last_say = now
	_voice.stream = st
	_voice.play()
	_duck(st.get_length() + 0.25)


## Fala na hora (menus): corta a fala anterior. Sem o arquivo voz/<nome>.wav, fica calado.
func say_now(fname: String) -> void:
	_voice.stop()
	var path := "res://voz/%s.wav" % fname
	if not voice_on or fname == "" or not ResourceLoader.exists(path):
		return
	if not _voice_cache.has(fname):
		_voice_cache[fname] = load(path)
	_last_say = Time.get_ticks_msec() / 1000.0
	_voice.stream = _voice_cache[fname]
	_voice.play()
	_duck(_voice.stream.get_length() + 0.25)


func _duck(secs: float) -> void:
	if _duck_tw != null:
		_duck_tw.kill()
	AudioServer.set_bus_volume_db(_bus, -8.0)
	_duck_tw = create_tween()
	_duck_tw.tween_interval(secs)
	_duck_tw.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(_bus, v), -8.0, 0.0, 0.4)


## 0 musica e voz | 1 so musica | 2 so voz | 3 mudo
func sound_mode() -> int:
	if music_on and voice_on:
		return 0
	if music_on:
		return 1
	return 2 if voice_on else 3


func sound_mode_label() -> String:
	return ["música e voz", "só música", "só voz", "mudo"][sound_mode()]


func cycle_sound_mode() -> void:
	var m := (sound_mode() + 1) % 4
	set_music_on(m == 0 or m == 1)
	voice_on = (m == 0 or m == 2)
	Save.data["settings"]["music"] = music_on
	Save.data["settings"]["voice"] = voice_on
	Save.save()


## Alterna a musica e guarda a escolha no perfil.
func toggle_music() -> void:
	set_music_on(not music_on)
	Save.set_setting("music", music_on)


func play(n: String) -> void:
	Tremor.sound(n)
	if not sfx.has(n):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = sfx[n]
	p.play()


## Silencio de repente: e o que faz o susto funcionar.
func hush(secs: float) -> void:
	if _duck_tw != null:
		_duck_tw.kill()
	AudioServer.set_bus_volume_db(_bus, -40.0)
	_duck_tw = create_tween()
	_duck_tw.tween_interval(secs)
	_duck_tw.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(_bus, v), -24.0, 0.0, 1.2)


func back_to_world_music() -> void:
	music(_biome)


## Troca a musica com uma transicao suave. Cada faixa lembra onde parou.
func music(i: int) -> void:
	if i == _cur or _tracks.is_empty():
		return
	if _cur >= 0 and _music.playing:
		_pos[_cur] = _music.get_playback_position()
	var first := _cur < 0
	_cur = i
	if _tw != null:
		_tw.kill()
	_tw = create_tween()
	if not first:
		_tw.tween_property(_music, "volume_db", -40.0, 0.25)
	_tw.tween_callback(_apply.bind(i))
	_tw.tween_property(_music, "volume_db", MUSIC_DB + float(MUSIC_GAIN[i]), 0.4)


func _apply(i: int) -> void:
	var st: AudioStreamWAV = _tracks[i]
	_music.stream = st
	_set_pitch()
	_music.play(fmod(float(_pos[i]), st.get_length()))
	_music.stream_paused = not music_on


# ----------------------------------------------------------- efeitos sintetizados

func _wave(samples: PackedFloat32Array) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = SFX_RATE
	s.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	s.data = bytes
	return s


func _seq(freqs: Array, note_dur: float, vol: float, sweep: float = 0.0, noise: float = 0.0) -> AudioStreamWAV:
	var arr := PackedFloat32Array()
	var n := int(note_dur * SFX_RATE)
	for fr in freqs:
		var ph := 0.0
		for i in n:
			var p := float(i) / float(n)
			var f: float = float(fr) * (1.0 + sweep * p)
			ph += TAU * f / float(SFX_RATE)
			var v := sin(ph) + 0.25 * sin(ph * 2.0)
			if noise > 0.0:
				v = lerpf(v, randf() * 2.0 - 1.0, noise)
			var env := minf(1.0, float(i) / 80.0) * pow(1.0 - p, 1.4)
			arr.append(v * vol * env)
	return _wave(arr)


func _build_sfx() -> void:
	sfx["jump"] = _seq([330.0], 0.16, 0.5, 1.2)
	sfx["apple1"] = _seq([880.0, 1320.0], 0.06, 0.45)
	sfx["apple2"] = _seq([988.0, 1480.0], 0.06, 0.45)
	sfx["apple3"] = _seq([1109.0, 1661.0], 0.06, 0.45)
	sfx["apple4"] = _seq([1319.0, 1976.0], 0.06, 0.45)
	sfx["heart"] = _seq([523.0, 659.0, 784.0], 0.09, 0.5)
	sfx["star"] = _seq([523.0, 659.0, 784.0, 1046.0, 1318.0, 1568.0], 0.07, 0.5)
	sfx["hit"] = _seq([220.0], 0.28, 0.6, -0.6, 0.35)
	sfx["smash"] = _seq([440.0, 330.0], 0.08, 0.5, -0.3, 0.2)
	sfx["over"] = _seq([392.0, 330.0, 262.0], 0.22, 0.5)
	sfx["start"] = _seq([523.0, 659.0, 784.0], 0.1, 0.5)
	sfx["blip"] = _seq([700.0], 0.06, 0.4)
	sfx["land"] = _seq([140.0], 0.09, 0.45, -0.5, 0.2)
	sfx["tweet"] = _seq([2000.0, 2600.0, 2200.0, 2800.0], 0.045, 0.22, 0.25)
	sfx["screech"] = _seq([2600.0], 0.28, 0.30, -0.55, 0.15)
	sfx["whistle"] = _seq([2400.0], 0.55, 0.28, -0.8)
	sfx["zip"] = _seq([700.0], 0.16, 0.35, 2.0)
	sfx["power"] = _seq([220.0], 0.7, 0.5, 6.0, 0.08)
	sfx["powerdown"] = _seq([900.0], 0.5, 0.4, -0.85)
	sfx["beat"] = _seq([70.0, 60.0], 0.12, 0.7, -0.3)
	sfx["record"] = _seq([523.0, 523.0, 523.0, 784.0, 659.0, 784.0, 1046.0, 1046.0, 1318.0], 0.11, 0.5)
	sfx["shield"] = _seq([500.0, 760.0, 1000.0], 0.07, 0.45)
	sfx["phase"] = _seq([523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0, 1318.0], 0.09, 0.5)
	sfx["combo"] = _seq([784.0, 988.0, 1175.0], 0.06, 0.45)
	sfx["sticker"] = _seq([784.0, 988.0, 1319.0, 1568.0], 0.08, 0.5)
