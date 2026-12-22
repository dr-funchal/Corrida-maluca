extends SceneTree
## Ferramenta (so para o desenvolvimento): compoe as musicas do jogo e salva em audio/musica_N.wav
##   0 Campo   1 Deserto   2 Neve   3 Doces   4 Espaco   5 Superpoder
##   6 Restaurante   7 Amazonia   8 China Antiga   9 Reino Magico   10 Franca Encantada   11 Final   12 Mansao do Susto   13 Reino do Inverno
## Para gerar so algumas: acrescente os numeros no fim, ex.: ... gerar_musica.gd -- 6 7
## Uso: godot --headless --path . --script tools/gerar_musica.gd

const MRATE := 22050
var _rng := 987654321


func _init() -> void:
	var names := ["Campo", "Deserto", "Neve", "Doces", "Espaço", "Superpoder", "Restaurante", "Amazônia", "China Antiga", "Reino Mágico", "França Encantada", "Final", "Mansão do Susto", "Reino do Inverno", "Cidade do Outro Lado"]
	var only := OS.get_cmdline_user_args()
	for i in names.size():
		if not only.is_empty() and not str(i) in only:
			continue
		var st: AudioStreamWAV = _music_campo() if i == 0 else _track(_spec(i))
		var err := st.save_to_wav("res://audio/musica_%d.wav" % i)
		print("faixa ", i, " (", names[i], ") salva, erro=", err)
	quit(0)


func _wave(samples: PackedFloat32Array, loop: bool = false, rate: int = MRATE) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	s.data = bytes
	return s


## Escala: graus 1..7 a partir da tonica; graus >7 sobem uma oitava, <=0 descem.
func _deg(root: int, sc: Array, d: int) -> int:
	var i := d - 1
	var oct := floori(float(i) / 7.0)
	var idx := i - oct * 7
	return root + oct * 12 + int(sc[idx])


func _noise() -> float:
	_rng = (_rng * 1664525 + 1013904223) & 0x7fffffff
	return float(_rng) / 1073741824.0 - 1.0


## Tipos de voz: 0 lead pulso, 1 sino, 2 marimba, 3 saw, 4 arpejo fino, 5 baixo, 6 baixo saw, 7 pad, 8 pluck
func _voice(arr: PackedFloat32Array, start: int, f: float, dur: int, type: int, vol: float, vib_amt: float = 0.0) -> void:
	var R := float(MRATE)
	var ph := 0.0
	var ph2 := 0.0
	for i in dur:
		var tt := float(i) / R
		var vib := 1.0
		if vib_amt > 0.0 and tt > 0.08:
			vib += vib_amt * sin(tt * 38.0)
		ph += f * vib / R
		var fr := ph - floorf(ph)
		var v := 0.0
		var env := minf(1.0, float(i) / 70.0)
		var rel := minf(1.0, float(dur - i) / 220.0)
		match type:
			0:
				v = (0.55 if fr < 0.3 else -0.55) + sin(ph * TAU) * 0.45
				env *= (0.55 + 0.45 * exp(-tt * 9.0)) * rel
			1:
				v = sin(ph * TAU) + 0.5 * sin(ph * TAU * 2.76) * exp(-tt * 6.0) + 0.25 * sin(ph * TAU * 5.4) * exp(-tt * 10.0)
				env *= exp(-tt * 3.2) * rel
			2:
				v = sin(ph * TAU) + 0.4 * sin(ph * TAU * 4.0) * exp(-tt * 20.0)
				env *= exp(-tt * 14.0) * rel
			3:
				ph2 += f * vib * 1.006 / R
				var fr2 := ph2 - floorf(ph2)
				v = ((fr * 2.0 - 1.0) + (fr2 * 2.0 - 1.0)) * 0.5
				env *= (0.7 + 0.3 * exp(-tt * 6.0)) * rel
			4:
				v = 1.0 if fr < 0.125 else -1.0
				env *= exp(-tt * 24.0)
			5:
				v = sin(ph * TAU) * 0.7 + (0.2 if fr < 0.5 else -0.2)
				env *= exp(-tt * 4.0) * rel
			6:
				v = (fr * 2.0 - 1.0) * 0.6 + sin(ph * TAU) * 0.4
				env *= (0.6 + 0.4 * exp(-tt * 5.0)) * rel
			7:
				v = sin(ph * TAU) * 0.6 + sin(ph * TAU * 2.0) * 0.2 + (fr * 2.0 - 1.0) * 0.15
				env *= minf(1.0, float(i) / 6000.0) * rel
			8:
				v = sin(ph * TAU) + 0.3 * sin(ph * TAU * 3.0)
				env *= exp(-tt * 16.0)
		arr[start + i] += v * vol * env


func _kick(arr: PackedFloat32Array, start: int, vol: float) -> void:
	var R := float(MRATE)
	var kph := 0.0
	for i in int(0.16 * R):
		var tt := float(i) / R
		kph += (48.0 + 150.0 * exp(-tt * 30.0)) / R
		arr[start + i] += sin(kph * TAU) * exp(-tt * 16.0) * vol


func _snare(arr: PackedFloat32Array, start: int, vol: float) -> void:
	var R := float(MRATE)
	for i in int(0.15 * R):
		var tt := float(i) / R
		arr[start + i] += (_noise() * 0.8 + sin(tt * TAU * 190.0) * 0.4) * exp(-tt * 24.0) * vol


func _hat(arr: PackedFloat32Array, start: int, open: bool, vol: float) -> void:
	var R := float(MRATE)
	var prev := 0.0
	for i in int((0.12 if open else 0.04) * R):
		var tt := float(i) / R
		var nz := _noise()
		arr[start + i] += (nz - prev) * exp(-tt * (28.0 if open else 110.0)) * vol
		prev = nz


func _crash(arr: PackedFloat32Array, start: int, vol: float) -> void:
	var R := float(MRATE)
	var prev := 0.0
	for i in int(0.55 * R):
		var tt := float(i) / R
		var nz := _noise()
		arr[start + i] += (nz - prev) * exp(-tt * 6.0) * vol
		prev = nz


func _track(sp: Dictionary) -> AudioStreamWAV:
	var R := float(MRATE)
	var step := 60.0 / float(sp["bpm"]) / 4.0
	var sps := int(step * R)
	var lead: Array = sp["lead"]
	var chords: Array = sp["chords"]
	var nb := lead.size()
	var bars := nb * 2
	var n := sps * 16 * bars
	var arr := PackedFloat32Array()
	arr.resize(n + 12000)
	var root: int = sp["root"]
	var sc: Array = sp["scale"]
	var dr: Dictionary = sp["drums"]
	var arp_seq: Array = sp["arp_seq"]
	for gb in bars:
		var b := gb % nb
		var pass_i := gb / nb
		var ch: Array = chords[b]
		var lift: int = int(sp["lift"]) if pass_i == 1 else 0
		# melodia
		for e in 8:
			var d: int = lead[b][e]
			if d == 0:
				continue
			var m := _deg(root, sc, d) + lift
			_voice(arr, (gb * 16 + e * 2) * sps, _hz(float(m)), int(float(sps) * float(sp["lead_len"])), int(sp["lead_type"]), float(sp["lead_vol"]), float(sp["vib"]))
		# baixo
		var bp: Array = sp["bass_pat"]
		for e in 8:
			var off: int = bp[e]
			if off == -99:
				continue
			_voice(arr, (gb * 16 + e * 2) * sps, _hz(float(int(ch[0]) + off)), int(float(sps) * 1.7), int(sp["bass_type"]), float(sp["bass_vol"]))
		# arpejo
		var tones: Array = ch[1]
		var astep: int = sp["arp_step"]
		for s16 in range(0, 16, astep):
			var m2: int = int(tones[int(arp_seq[s16]) % tones.size()]) + int(sp["arp_shift"])
			_voice(arr, (gb * 16 + s16) * sps, _hz(float(m2)), int(float(sps) * float(sp["arp_len"])), int(sp["arp_type"]), float(sp["arp_vol"]))
		# pad
		if sp["pad"] > 0.0:
			for tnote in tones:
				_voice(arr, gb * 16 * sps, _hz(float(int(tnote) - 12)), 16 * sps, 7, float(sp["pad"]))
		# bateria
		var kicks: Array = dr["kick"]
		var snares: Array = dr["snare"]
		if pass_i == 1 and dr.has("kick2"):
			kicks = dr["kick2"]
		if b == nb - 1 and dr.has("fill"):
			snares = dr["fill"]
		for k in kicks:
			_kick(arr, (gb * 16 + int(k)) * sps, float(dr["kick_vol"]))
		for sn in snares:
			_snare(arr, (gb * 16 + int(sn)) * sps, float(dr["snare_vol"]))
		for h in dr["hat"]:
			_hat(arr, (gb * 16 + int(h)) * sps, false, float(dr["hat_vol"]))
		for h in dr["open"]:
			_hat(arr, (gb * 16 + int(h)) * sps, true, float(dr["hat_vol"]))
		if b == 0 and dr.has("crash"):
			_crash(arr, gb * 16 * sps, float(dr["crash"]))
	arr.resize(n)
	var y := 0.0
	var lp: float = sp["lp"]
	for i in n:
		var x := arr[i] * 0.9
		x = x / (1.0 + absf(x) * 0.6)
		y += lp * (x - y)
		arr[i] = y * 1.25
	return _wave(arr, true, MRATE)


func _spec(i: int) -> Dictionary:
	match i:
		1:  # DESERTO: escala frigia dominante em Re, groove de tambor arabe
			return {
				"bpm": 126, "root": 62, "scale": [0, 1, 4, 5, 7, 8, 10], "lift": 12,
				"lead": [[5, 0, 4, 3, 2, 0, 1, 0], [2, 3, 0, 3, 2, 1, 2, 0], [5, 0, 6, 5, 4, 0, 3, 0], [4, 3, 2, 0, 1, 0, 0, 0],
					[1, 2, 3, 0, 5, 0, 5, 6], [8, 0, 7, 6, 5, 0, 4, 3], [5, 6, 5, 4, 3, 0, 2, 3], [4, 3, 2, 0, 1, 0, 2, 0]],
				"chords": [[38, [62, 66, 69, 74]], [38, [62, 66, 69, 74]], [39, [63, 67, 70, 75]], [38, [62, 66, 69, 74]],
					[38, [62, 66, 69, 74]], [39, [63, 67, 70, 75]], [39, [63, 67, 70, 75]], [38, [62, 66, 69, 74]]],
				"lead_type": 0, "lead_vol": 0.17, "lead_len": 1.9, "vib": 0.012,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, 0, -99, 0, 0, 7, -99, 0],
				"arp_type": 8, "arp_vol": 0.08, "arp_len": 2.0, "arp_step": 2, "arp_shift": 0, "arp_seq": [0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 2, 1, 0, 1, 2, 3],
				"pad": 0.0, "lp": 0.6,
				"drums": {"kick": [0, 3, 10], "kick2": [0, 3, 6, 10], "snare": [4, 12, 14], "fill": [4, 10, 12, 13, 14, 15],
					"hat": [0, 2, 4, 6, 8, 10, 12], "open": [14], "kick_vol": 0.5, "snare_vol": 0.22, "hat_vol": 0.1, "crash": 0.1},
			}
		12:  # MANSAO DO SUSTO: caixinha de musica torta sobre baixo que anda na ponta dos pes
			return {
				"bpm": 92, "root": 57, "scale": [0, 2, 3, 6, 7, 8, 11], "lift": 12,
				"lead": [[8, 0, 0, 7, 0, 0, 4, 0], [5, 0, 0, 0, 3, 0, 0, 0], [6, 0, 0, 5, 0, 0, 2, 0], [4, 0, 0, 0, 0, 0, 7, 0],
					[8, 0, 10, 0, 0, 9, 0, 0], [7, 0, 0, 4, 0, 0, 0, 0], [3, 0, 4, 0, 6, 0, 7, 0], [4, 0, 0, 0, 0, 0, 0, 0]],
				"chords": [[33, [57, 60, 63, 69]], [33, [57, 60, 64, 68]], [41, [53, 56, 60, 65]], [40, [56, 59, 62, 68]],
					[33, [57, 60, 63, 69]], [39, [57, 60, 63, 66]], [41, [53, 56, 60, 65]], [40, [56, 59, 62, 68]]],
				"lead_type": 1, "lead_vol": 0.20, "lead_len": 6.0, "vib": 0.006,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, -99, -99, 6, -99, -99, 1, -99],
				"arp_type": 2, "arp_vol": 0.05, "arp_len": 1.4, "arp_step": 4, "arp_shift": 12, "arp_seq": [0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0, 3, 0, 0, 0],
				"pad": 0.05, "lp": 0.34,
				"drums": {"kick": [0, 3], "snare": [], "hat": [4, 12], "open": [], "kick_vol": 0.30, "snare_vol": 0.0, "hat_vol": 0.05},
			}
		14:  # CIDADE DO OUTRO LADO: sintetizador noturno, baixo pulsando e arpejo que nao para
			return {
				"bpm": 124, "root": 57, "scale": [0, 2, 3, 5, 7, 8, 10], "lift": 12,
				"lead": [[8, 0, 0, 7, 0, 5, 0, 0], [6, 0, 0, 7, 0, 4, 0, 0], [5, 0, 0, 6, 0, 8, 0, 10], [9, 0, 7, 0, 5, 0, 0, 0],
					[8, 0, 0, 10, 0, 12, 0, 0], [11, 0, 10, 0, 8, 0, 7, 0], [6, 0, 8, 0, 10, 0, 9, 7], [8, 0, 0, 0, 5, 0, 0, 0]],
				"chords": [[45, [57, 60, 64, 69]], [41, [57, 60, 65, 69]], [48, [60, 64, 67, 72]], [43, [59, 62, 67, 71]],
					[45, [57, 60, 64, 69]], [38, [57, 62, 65, 69]], [41, [57, 60, 65, 69]], [43, [59, 62, 67, 71]]],
				"lead_type": 0, "lead_vol": 0.14, "lead_len": 2.6, "vib": 0.010,
				"bass_type": 5, "bass_vol": 0.32, "bass_pat": [0, 0, 0, 0, 0, 0, 12, 0],
				"arp_type": 4, "arp_vol": 0.07, "arp_len": 1.3, "arp_step": 1, "arp_shift": 12, "arp_seq": [0, 1, 2, 3, 1, 2, 3, 2, 0, 1, 2, 3, 2, 3, 1, 2],
				"pad": 0.05, "lp": 0.5,
				"drums": {"kick": [0, 8], "kick2": [0, 8, 14], "snare": [4, 12], "fill": [4, 12, 13, 14, 15], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.50, "snare_vol": 0.22, "hat_vol": 0.08, "crash": 0.12},
			}
		13:  # REINO DO INVERNO: valsa de sinos com passo de aventura
			return {
				"bpm": 116, "root": 62, "scale": [0, 2, 3, 5, 7, 9, 10], "lift": 12,
				"lead": [[1, 0, 5, 0, 4, 5, 7, 0], [6, 0, 5, 0, 3, 0, 0, 0], [4, 0, 8, 0, 7, 6, 5, 0], [3, 4, 5, 0, 2, 0, 0, 0],
					[8, 0, 9, 0, 10, 0, 7, 0], [6, 7, 8, 0, 5, 0, 0, 0], [4, 0, 3, 0, 6, 0, 5, 4], [2, 0, 3, 0, 1, 0, 0, 0]],
				"chords": [[38, [62, 65, 69, 74]], [36, [60, 64, 67, 72]], [43, [59, 62, 67, 71]], [45, [60, 64, 69, 72]],
					[41, [60, 65, 69, 72]], [36, [60, 64, 67, 72]], [43, [59, 62, 67, 71]], [38, [62, 65, 69, 74]]],
				"lead_type": 1, "lead_vol": 0.20, "lead_len": 4.5, "vib": 0.0,
				"bass_type": 5, "bass_vol": 0.26, "bass_pat": [0, -99, 0, 7, -99, 0, 7, -99],
				"arp_type": 8, "arp_vol": 0.06, "arp_len": 2.4, "arp_step": 2, "arp_shift": 12, "arp_seq": [0, 1, 1, 1, 2, 1, 3, 1, 2, 1, 1, 1, 3, 1, 2, 1],
				"pad": 0.05, "lp": 0.45,
				"drums": {"kick": [0, 6, 10], "snare": [8], "hat": [2, 4, 12, 14], "open": [], "kick_vol": 0.34, "snare_vol": 0.10, "hat_vol": 0.07},
			}
		2:  # NEVE: sinos e brilho, calma e magica
			return {
				"bpm": 108, "root": 65, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 12,
				"lead": [[3, 0, 5, 0, 8, 0, 5, 0], [3, 0, 6, 0, 8, 0, 6, 0], [4, 0, 6, 0, 8, 0, 6, 0], [5, 0, 7, 0, 9, 0, 7, 5],
					[8, 0, 5, 0, 3, 0, 5, 0], [6, 0, 3, 0, 6, 0, 8, 0], [8, 0, 6, 0, 4, 0, 6, 8], [7, 0, 5, 0, 7, 0, 9, 0]],
				"chords": [[41, [65, 69, 72, 77]], [38, [62, 65, 69, 74]], [34, [70, 74, 77, 82]], [48, [72, 76, 79, 84]],
					[41, [65, 69, 72, 77]], [38, [62, 65, 69, 74]], [34, [70, 74, 77, 82]], [48, [72, 76, 79, 84]]],
				"lead_type": 1, "lead_vol": 0.20, "lead_len": 5.0, "vib": 0.0,
				"bass_type": 5, "bass_vol": 0.22, "bass_pat": [0, -99, 0, -99, 7, -99, 0, -99],
				"arp_type": 1, "arp_vol": 0.05, "arp_len": 4.0, "arp_step": 2, "arp_shift": 0, "arp_seq": [0, 1, 2, 3, 2, 1, 2, 3, 0, 1, 2, 3, 2, 1, 3, 2],
				"pad": 0.045, "lp": 0.42,
				"drums": {"kick": [0, 8], "kick2": [0, 8, 10], "snare": [12], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.32, "snare_vol": 0.10, "hat_vol": 0.07},
			}
		3:  # DOCES: saltitante, marimba e staccato
			return {
				"bpm": 148, "root": 67, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 12,
				"lead": [[5, 0, 5, 3, 5, 0, 8, 0], [6, 0, 6, 3, 5, 0, 3, 0], [4, 0, 4, 6, 8, 0, 6, 4], [5, 0, 7, 0, 9, 0, 7, 5],
					[8, 0, 8, 5, 3, 5, 8, 0], [6, 0, 8, 0, 10, 8, 6, 0], [8, 6, 4, 6, 8, 0, 6, 0], [7, 5, 7, 9, 8, 0, 0, 0]],
				"chords": [[43, [67, 71, 74, 79]], [40, [64, 67, 71, 76]], [48, [60, 64, 67, 72]], [50, [62, 66, 69, 74]],
					[43, [67, 71, 74, 79]], [40, [64, 67, 71, 76]], [48, [60, 64, 67, 72]], [50, [62, 66, 69, 74]]],
				"lead_type": 2, "lead_vol": 0.22, "lead_len": 1.3, "vib": 0.0,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, -99, 7, -99, 0, -99, 7, 12],
				"arp_type": 8, "arp_vol": 0.07, "arp_len": 1.6, "arp_step": 2, "arp_shift": 12, "arp_seq": [0, 2, 1, 3, 2, 1, 0, 2, 1, 3, 2, 1, 0, 2, 3, 1],
				"pad": 0.0, "lp": 0.6,
				"drums": {"kick": [0, 8], "kick2": [0, 6, 8, 14], "snare": [4, 12], "fill": [4, 12, 13, 14, 15],
					"hat": [0, 2, 4, 6, 8, 10, 12], "open": [14], "kick_vol": 0.45, "snare_vol": 0.28, "hat_vol": 0.11, "crash": 0.08},
			}
		4:  # ESPACO: synthwave, baixo pulsante e arpejos
			return {
				"bpm": 132, "root": 64, "scale": [0, 2, 3, 5, 7, 8, 10], "lift": 0,
				"lead": [[8, 0, 0, 5, 0, 7, 8, 0], [6, 0, 0, 8, 0, 6, 5, 0], [5, 0, 7, 0, 10, 0, 7, 5], [7, 0, 9, 0, 11, 0, 9, 7],
					[12, 0, 0, 8, 0, 10, 12, 0], [10, 0, 8, 6, 0, 8, 10, 0], [9, 0, 7, 0, 9, 0, 11, 0], [11, 0, 9, 7, 0, 0, 0, 0]],
				"chords": [[40, [64, 67, 71, 76]], [36, [60, 64, 67, 72]], [43, [67, 71, 74, 79]], [38, [62, 66, 69, 74]],
					[40, [64, 67, 71, 76]], [36, [60, 64, 67, 72]], [38, [62, 66, 69, 74]], [38, [62, 66, 69, 74]]],
				"lead_type": 3, "lead_vol": 0.15, "lead_len": 3.2, "vib": 0.005,
				"bass_type": 6, "bass_vol": 0.30, "bass_pat": [0, 0, 12, 0, 0, 0, 12, 0],
				"arp_type": 4, "arp_vol": 0.06, "arp_len": 1.1, "arp_step": 1, "arp_shift": 0, "arp_seq": [0, 1, 2, 3, 2, 1, 2, 3, 0, 1, 2, 3, 2, 1, 3, 2],
				"pad": 0.05, "lp": 0.5,
				"drums": {"kick": [0, 4, 8, 12], "kick2": [0, 4, 8, 12, 14], "snare": [4, 12], "fill": [4, 12, 13, 14, 15],
					"hat": [0, 2, 4, 6, 8, 10, 12], "open": [14], "kick_vol": 0.5, "snare_vol": 0.26, "hat_vol": 0.10, "crash": 0.12},
			}
		6:  # RESTAURANTE: tarantela alegre
			return {
				"bpm": 144, "root": 60, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 12,
				"lead": [[5, 6, 5, 3, 5, 0, 8, 0], [7, 8, 7, 5, 4, 0, 2, 0], [4, 5, 4, 2, 4, 0, 7, 0], [6, 7, 6, 5, 3, 0, 1, 0],
					[8, 0, 8, 7, 6, 0, 8, 0], [6, 0, 6, 5, 4, 0, 6, 0], [5, 4, 3, 4, 5, 6, 7, 9], [8, 0, 5, 0, 8, 0, 0, 0]],
				"chords": [[48, [60, 64, 67, 72]], [43, [59, 62, 67, 71]], [43, [59, 62, 67, 71]], [48, [60, 64, 67, 72]],
					[41, [60, 65, 69, 72]], [41, [60, 65, 69, 72]], [43, [59, 62, 67, 71]], [48, [60, 64, 67, 72]]],
				"lead_type": 0, "lead_vol": 0.16, "lead_len": 1.5, "vib": 0.012,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, -99, -99, 0, 7, -99, -99, 7],
				"arp_type": 8, "arp_vol": 0.08, "arp_len": 1.6, "arp_step": 2, "arp_shift": 12, "arp_seq": [0, 0, 2, 0, 3, 0, 1, 0, 2, 0, 3, 0, 1, 0, 2, 0],
				"pad": 0.0, "lp": 0.6,
				"drums": {"kick": [0, 8], "kick2": [0, 6, 8], "snare": [4, 12], "fill": [4, 12, 14, 15], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.42, "snare_vol": 0.20, "hat_vol": 0.12, "crash": 0.08},
			}
		7:  # AMAZONIA: tambores, marimba e flauta pentatonica
			return {
				"bpm": 120, "root": 62, "scale": [0, 2, 4, 5, 7, 9, 10], "lift": 12,
				"lead": [[1, 0, 3, 5, 0, 5, 6, 5], [3, 0, 5, 3, 0, 2, 1, 0], [1, 0, 3, 5, 0, 6, 8, 6], [5, 0, 3, 5, 0, 0, 0, 0],
					[8, 0, 8, 6, 0, 5, 6, 0], [5, 0, 6, 5, 0, 3, 2, 0], [3, 5, 0, 6, 5, 0, 3, 2], [1, 0, 3, 2, 1, 0, 0, 0]],
				"chords": [[38, [62, 66, 69, 74]], [38, [62, 66, 69, 74]], [43, [62, 67, 71, 74]], [38, [62, 66, 69, 74]],
					[36, [60, 64, 67, 72]], [43, [62, 67, 71, 74]], [36, [60, 64, 67, 72]], [38, [62, 66, 69, 74]]],
				"lead_type": 2, "lead_vol": 0.24, "lead_len": 2.2, "vib": 0.0,
				"bass_type": 5, "bass_vol": 0.32, "bass_pat": [0, -99, -99, 0, -99, 0, 7, -99],
				"arp_type": 2, "arp_vol": 0.09, "arp_len": 1.6, "arp_step": 1, "arp_shift": 0, "arp_seq": [0, 2, 1, 3, 0, 2, 3, 1, 0, 2, 1, 3, 2, 1, 3, 2],
				"pad": 0.03, "lp": 0.52,
				"drums": {"kick": [0, 3, 6, 10, 12], "kick2": [0, 3, 6, 8, 10, 12, 14], "snare": [4, 14], "fill": [4, 7, 10, 12, 13, 14, 15],
					"hat": [0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14], "open": [], "kick_vol": 0.46, "snare_vol": 0.13, "hat_vol": 0.06},
			}
		8:  # CHINA ANTIGA: escala pentatonica (graus 1 2 3 5 6), cordas dedilhadas
			return {
				"bpm": 116, "root": 67, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 0,
				"lead": [[5, 0, 6, 8, 0, 6, 5, 0], [3, 0, 5, 6, 5, 3, 2, 0], [1, 0, 2, 3, 0, 5, 3, 2], [3, 0, 2, 1, 2, 0, 0, 0],
					[8, 0, 9, 10, 0, 9, 8, 6], [5, 0, 6, 8, 6, 5, 3, 0], [2, 3, 5, 0, 6, 5, 3, 2], [1, 0, 2, 0, 1, 0, 0, 0]],
				"chords": [[43, [67, 69, 74, 79]], [40, [64, 67, 71, 76]], [48, [64, 67, 72, 76]], [50, [62, 69, 74, 76]],
					[43, [67, 69, 74, 79]], [40, [64, 67, 71, 76]], [50, [62, 69, 74, 76]], [43, [67, 69, 74, 79]]],
				"lead_type": 0, "lead_vol": 0.13, "lead_len": 2.2, "vib": 0.018,
				"bass_type": 5, "bass_vol": 0.26, "bass_pat": [0, -99, -99, -99, 7, -99, 0, -99],
				"arp_type": 8, "arp_vol": 0.12, "arp_len": 3.2, "arp_step": 2, "arp_shift": 12, "arp_seq": [0, 0, 1, 0, 2, 0, 3, 0, 2, 0, 1, 0, 2, 0, 3, 0],
				"pad": 0.025, "lp": 0.5,
				"drums": {"kick": [0, 6, 8], "kick2": [0, 3, 6, 8, 11], "snare": [12], "fill": [8, 10, 12, 13, 14, 15], "hat": [4, 12], "open": [8],
					"kick_vol": 0.48, "snare_vol": 0.12, "hat_vol": 0.08, "crash": 0.14},
			}
		9:  # REINO MAGICO: valsinha de caixinha de musica em ritmo de corrida
			return {
				"bpm": 138, "root": 65, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 12,
				"lead": [[1, 0, 3, 0, 5, 0, 8, 0], [7, 0, 6, 0, 5, 0, 0, 0], [4, 0, 6, 0, 8, 0, 9, 0], [8, 0, 7, 0, 5, 0, 0, 0],
					[10, 0, 9, 8, 6, 0, 8, 0], [9, 0, 8, 7, 5, 0, 7, 0], [6, 7, 8, 0, 4, 0, 7, 0], [8, 0, 5, 0, 8, 0, 0, 0]],
				"chords": [[41, [65, 69, 72, 77]], [48, [64, 67, 72, 76]], [46, [65, 70, 74, 77]], [48, [64, 67, 72, 76]],
					[38, [65, 69, 74, 77]], [45, [64, 69, 72, 76]], [46, [65, 70, 74, 77]], [41, [65, 69, 72, 77]]],
				"lead_type": 1, "lead_vol": 0.20, "lead_len": 4.0, "vib": 0.0,
				"bass_type": 5, "bass_vol": 0.25, "bass_pat": [0, -99, 7, -99, 0, -99, 7, -99],
				"arp_type": 1, "arp_vol": 0.055, "arp_len": 3.0, "arp_step": 1, "arp_shift": 12, "arp_seq": [0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 2, 1, 0, 1, 2, 3],
				"pad": 0.045, "lp": 0.5,
				"drums": {"kick": [0, 8], "kick2": [0, 8, 14], "snare": [4, 12], "fill": [12, 14, 15], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.36, "snare_vol": 0.12, "hat_vol": 0.09, "crash": 0.1},
			}
		11:  # FINAL: hino de vitoria, sinos e baixo marchando
			return {
				"bpm": 116, "root": 60, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 12,
				"lead": [[5, 5, 5, 8, 0, 7, 8, 9], [10, 0, 9, 8, 0, 5, 0, 0], [6, 6, 6, 8, 0, 7, 6, 8], [9, 0, 8, 7, 0, 5, 0, 0],
					[8, 8, 8, 10, 0, 9, 10, 12], [11, 0, 10, 9, 0, 8, 0, 0], [6, 0, 8, 10, 9, 0, 7, 9], [8, 0, 0, 5, 8, 0, 0, 0]],
				"chords": [[48, [64, 67, 72, 76]], [45, [64, 69, 72, 76]], [41, [65, 69, 72, 77]], [43, [62, 67, 71, 74]],
					[48, [64, 67, 72, 76]], [40, [64, 67, 71, 76]], [41, [65, 69, 72, 77]], [48, [64, 67, 72, 76]]],
				"lead_type": 0, "lead_vol": 0.17, "lead_len": 2.2, "vib": 0.010,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, 0, 7, 0, 0, 7, 12, 7],
				"arp_type": 1, "arp_vol": 0.06, "arp_len": 3.0, "arp_step": 1, "arp_shift": 12, "arp_seq": [0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 2, 1, 0, 1, 2, 3],
				"pad": 0.05, "lp": 0.55,
				"drums": {"kick": [0, 8], "kick2": [0, 6, 8, 14], "snare": [4, 12], "fill": [4, 8, 10, 12, 13, 14, 15], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.45, "snare_vol": 0.2, "hat_vol": 0.09, "crash": 0.16},
			}
		10:  # FRANCA ENCANTADA: baile menor com jeito de acordeao
			return {
				"bpm": 134, "root": 57, "scale": [0, 2, 3, 5, 7, 8, 11], "lift": 12,
				"lead": [[8, 0, 9, 10, 0, 9, 8, 0], [7, 0, 8, 9, 0, 8, 7, 0], [6, 0, 8, 10, 0, 8, 6, 0], [5, 0, 7, 9, 0, 7, 5, 0],
					[4, 0, 6, 8, 0, 11, 10, 0], [8, 0, 10, 12, 0, 10, 8, 0], [7, 8, 9, 0, 11, 9, 7, 0], [8, 0, 5, 0, 8, 0, 0, 0]],
				"chords": [[45, [60, 64, 69, 72]], [40, [59, 64, 68, 71]], [41, [60, 65, 69, 72]], [40, [59, 64, 68, 71]],
					[38, [62, 65, 69, 74]], [45, [60, 64, 69, 72]], [40, [59, 64, 68, 71]], [45, [60, 64, 69, 72]]],
				"lead_type": 3, "lead_vol": 0.16, "lead_len": 1.9, "vib": 0.012,
				"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, -99, 7, -99, 0, -99, 7, -99],
				"arp_type": 8, "arp_vol": 0.09, "arp_len": 1.6, "arp_step": 2, "arp_shift": 12, "arp_seq": [0, 0, 2, 0, 1, 0, 3, 0, 0, 0, 2, 0, 1, 0, 3, 0],
				"pad": 0.03, "lp": 0.5,
				"drums": {"kick": [0, 8], "kick2": [0, 8, 10], "snare": [4, 12], "fill": [4, 12, 13, 14, 15], "hat": [2, 6, 10, 14], "open": [],
					"kick_vol": 0.42, "snare_vol": 0.17, "hat_vol": 0.09, "crash": 0.12},
			}
	# 5: SUPERPODER: rapida e triunfante
	return {
		"bpm": 176, "root": 60, "scale": [0, 2, 4, 5, 7, 9, 11], "lift": 0,
		"lead": [[8, 0, 10, 0, 12, 0, 10, 8], [9, 0, 7, 0, 9, 0, 12, 0], [13, 12, 10, 0, 8, 0, 10, 12], [12, 0, 13, 0, 15, 0, 13, 12],
			[15, 0, 12, 0, 10, 0, 12, 15], [14, 12, 9, 0, 12, 14, 16, 0], [13, 0, 15, 13, 12, 0, 10, 0], [14, 0, 16, 0, 14, 0, 12, 0]],
		"chords": [[48, [60, 64, 67, 72]], [43, [67, 71, 74, 79]], [45, [69, 72, 76, 81]], [41, [65, 69, 72, 77]],
			[48, [60, 64, 67, 72]], [43, [67, 71, 74, 79]], [41, [65, 69, 72, 77]], [43, [67, 71, 74, 79]]],
		"lead_type": 0, "lead_vol": 0.18, "lead_len": 1.6, "vib": 0.006,
		"bass_type": 5, "bass_vol": 0.30, "bass_pat": [0, 12, 0, 12, 0, 12, 0, 12],
		"arp_type": 4, "arp_vol": 0.075, "arp_len": 1.1, "arp_step": 1, "arp_shift": 0, "arp_seq": [0, 1, 2, 3, 2, 1, 2, 3, 0, 1, 2, 3, 2, 1, 3, 2],
		"pad": 0.0, "lp": 0.62,
		"drums": {"kick": [0, 4, 8, 12], "kick2": [0, 4, 8, 10, 12], "snare": [4, 12], "fill": [4, 8, 12, 13, 14, 15],
			"hat": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15], "open": [14], "kick_vol": 0.55, "snare_vol": 0.30, "hat_vol": 0.09, "crash": 0.14},
	}


func _hz(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)


## Gera a musica (roda numa thread para nao travar a abertura do jogo).
func _music_campo() -> AudioStreamWAV:
	var R := float(MRATE)
	var step := 60.0 / 152.0 / 4.0
	var sps := int(step * R)
	var bars := 16
	var n := sps * 16 * bars
	var arr := PackedFloat32Array()
	arr.resize(n + 8000)  # folga: notas do fim passam do limite e sao cortadas depois
	var lead := [
		[76, 0, 81, 0, 84, 83, 81, 76], [77, 0, 81, 0, 84, 0, 81, 77], [79, 0, 76, 79, 84, 0, 79, 76], [74, 0, 79, 0, 83, 0, 86, 83],
		[81, 0, 84, 0, 88, 86, 84, 81], [77, 0, 81, 84, 86, 84, 81, 77], [79, 83, 86, 83, 79, 0, 74, 76], [74, 76, 79, 83, 86, 0, 0, 0],
		[84, 0, 84, 81, 84, 0, 88, 0], [83, 0, 83, 79, 83, 0, 86, 0], [81, 0, 84, 0, 88, 0, 84, 81], [88, 86, 84, 81, 84, 0, 81, 0],
		[77, 81, 84, 0, 89, 0, 84, 81], [79, 83, 86, 0, 91, 0, 86, 83], [84, 0, 79, 0, 84, 0, 88, 0], [80, 0, 83, 0, 88, 0, 83, 80],
	]
	var chord_of_bar := [0, 1, 2, 3, 0, 1, 3, 3, 1, 3, 0, 0, 1, 3, 2, 4]
	var roots := [45, 41, 48, 43, 40]
	var arps := [[57, 60, 64, 69], [53, 57, 60, 65], [60, 64, 67, 72], [55, 59, 62, 67], [52, 56, 59, 64]]
	var arp_seq := [0, 1, 2, 3, 2, 1, 2, 3, 0, 1, 2, 3, 2, 1, 3, 2]
	var bass_pat := [0, 0, 12, 0, 0, 7, 12, 0]
	var rng := 12345
	for b in bars:
		var ch: int = chord_of_bar[b]
		# melodia
		for e in 8:
			var m: int = lead[b][e]
			if m <= 0:
				continue
			var start := (b * 16 + e * 2) * sps
			var f := _hz(float(m))
			var dur := int(float(sps) * 1.8)
			var ph := 0.0
			for i in dur:
				var tt := float(i) / R
				var vib := 1.0
				if tt > 0.08:
					vib += 0.006 * sin(tt * 38.0)
				ph += f * vib / R
				var fr := ph - floorf(ph)
				var w := (0.55 if fr < 0.3 else -0.55) + sin(ph * TAU) * 0.45
				var env := minf(1.0, float(i) / 90.0) * (0.55 + 0.45 * exp(-tt * 9.0)) * minf(1.0, float(dur - i) / 250.0)
				arr[start + i] += w * 0.17 * env
		# baixo
		for e in 8:
			var start := (b * 16 + e * 2) * sps
			var f := _hz(float(int(roots[ch]) + int(bass_pat[e])))
			var dur := int(float(sps) * 1.7)
			var ph := 0.0
			for i in dur:
				var tt := float(i) / R
				ph += f / R
				var fr := ph - floorf(ph)
				var w := sin(ph * TAU) * 0.7 + (0.2 if fr < 0.5 else -0.2)
				var env := minf(1.0, float(i) / 60.0) * exp(-tt * 4.0) * minf(1.0, float(dur - i) / 200.0)
				arr[start + i] += w * 0.32 * env
		# arpejo rapido
		for s16 in 16:
			var start := (b * 16 + s16) * sps
			var m: int = arps[ch][arp_seq[s16]]
			var f := _hz(float(m))
			var dur := int(float(sps) * 1.1)
			var ph := 0.0
			for i in dur:
				var tt := float(i) / R
				ph += f / R
				var fr := ph - floorf(ph)
				arr[start + i] += (1.0 if fr < 0.125 else -1.0) * 0.07 * exp(-tt * 24.0)
		# bateria
		var kicks := [0, 4, 8, 12]
		var snares := [4, 12]
		if b >= 8:
			kicks = [0, 4, 8, 10, 12]
		if b % 8 == 7:
			kicks = [0, 4, 8]
			snares = [4, 12, 13, 14, 15]
		for k in kicks:
			var start := (b * 16 + int(k)) * sps
			var kph := 0.0
			for i in int(0.16 * R):
				var tt := float(i) / R
				kph += (48.0 + 150.0 * exp(-tt * 30.0)) / R
				arr[start + i] += sin(kph * TAU) * exp(-tt * 16.0) * 0.55
		for sn in snares:
			var start := (b * 16 + int(sn)) * sps
			for i in int(0.15 * R):
				var tt := float(i) / R
				rng = (rng * 1664525 + 1013904223) & 0x7fffffff
				var nz := float(rng) / 1073741824.0 - 1.0
				arr[start + i] += (nz * 0.8 + sin(tt * TAU * 190.0) * 0.4) * exp(-tt * 24.0) * 0.30
		for h in 8:
			var step16 := h * 2
			var start := (b * 16 + step16) * sps
			var open := (step16 == 14)
			var hlen := int((0.12 if open else 0.04) * R)
			var prev := 0.0
			for i in hlen:
				var tt := float(i) / R
				rng = (rng * 1664525 + 1013904223) & 0x7fffffff
				var nz := float(rng) / 1073741824.0 - 1.0
				arr[start + i] += (nz - prev) * exp(-tt * (28.0 if open else 110.0)) * 0.13
				prev = nz
		if b % 8 == 0:
			var start := b * 16 * sps
			var prev := 0.0
			for i in int(0.55 * R):
				var tt := float(i) / R
				rng = (rng * 1664525 + 1013904223) & 0x7fffffff
				var nz := float(rng) / 1073741824.0 - 1.0
				arr[start + i] += (nz - prev) * exp(-tt * 6.0) * 0.12
				prev = nz
	arr.resize(n)
	var y := 0.0
	for i in n:
		var x := arr[i] * 0.9
		x = x / (1.0 + absf(x) * 0.6)
		y += 0.62 * (x - y)
		arr[i] = y * 1.25
	return _wave(arr, true, MRATE)
