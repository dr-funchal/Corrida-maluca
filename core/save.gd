extends Node
## Salvamento (autoload "Save"). Um perfil por crianca, em JSON versionado.
## v3: {"v":3, "settings":{"music":true}, "players":[{history, apples, costumes, equipped, stickers, daily}, ...]}
## O formato antigo (v2: h0/h1/music) e migrado na primeira abertura; uma copia fica em save_v2.bak.

const PATH := "user://save.json"
const BACKUP := "user://save_v2.bak"
const VERSION := 3
## 2 = cinco mundos com 22 fases sem repeticao. Saves antigos tem as estrelas convertidas pelo cenario.
const LAYOUT := 2
const LAYOUT_BACKUP := "user://save_antes_dos_mundos.json"
## cenario de cada uma das 29 fases antigas
const OLD_BIOMES := [0, 1, 2, 3, 4, 0, 1, 2, 3, 4, 0, 10, 11, 12, 4, 5, 6, 7, 8, 9, 13, 14, 15, 16, 17, 18, 19, 20, 21]
## Zerada geral pedida pela familia: aumente RESET para zerar de novo recordes e macas de todos, uma vez so por
## aparelho. Fantasias, figurinhas, estrelas e mundos abertos ficam. O save anterior vai para RESET_BACKUP.
const RESET := 2
const RESET_BACKUP := "user://save_antes_de_zerar_%d.json"
const HISTORY_MAX := 300
const Players = preload("res://data/players.gd")
const Worlds = preload("res://data/worlds.gd")

var enabled := true            # testes automaticos desligam a gravacao
var data: Dictionary = {}


func _ready() -> void:
	data = _defaults()
	_load()


func _defaults() -> Dictionary:
	var ps: Array = []
	for i in Players.count():
		ps.append(new_player())
	return {"v": VERSION, "layout": LAYOUT, "settings": {"music": true}, "players": ps, "relay_best": 0, "reset": RESET}


func new_player() -> Dictionary:
	return {"history": [], "apples": 0, "costumes": [], "equipped": {}, "stickers": [], "daily": {}, "stats": {},
		"world": 0, "stars": {}, "wins": 0, "skill": 1.0}


func _load() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var text := FileAccess.get_file_as_string(PATH)
	var d: Variant = JSON.parse_string(text)
	if not d is Dictionary:
		return
	if int(d.get("v", 1)) >= 3:
		_merge(d)
		if int(data["layout"]) < LAYOUT and DirAccess.copy_absolute(PATH, LAYOUT_BACKUP) == OK:
			convert_layout()
			save()
		if int(data["reset"]) < RESET:
			_reset_scores()
	else:
		DirAccess.copy_absolute(PATH, BACKUP)
		_migrate_v2(d)
		_reset_scores()


## Estrelas das fases antigas vao para a fase nova do mesmo cenario; o que era repetido se junta.
func convert_layout() -> void:
	for p in data["players"]:
		var old: Dictionary = p["stars"]
		var stars := {}
		var far := 0
		for k in old:
			var i := int(k)
			if i < 0 or i >= OLD_BIOMES.size():
				continue
			var n: int = Worlds.BIOMES.find(OLD_BIOMES[i])
			stars[str(n)] = int(stars.get(str(n), 0)) | int(old[k])
			if int(old[k]) & 1 != 0:
				far = maxi(far, Worlds.world_of(n))
		p["stars"] = stars
		p["world"] = far
	data["layout"] = LAYOUT


## So zera se a copia do save anterior foi mesmo gravada.
func _reset_scores() -> void:
	if DirAccess.copy_absolute(PATH, RESET_BACKUP % RESET) != OK:
		return
	for p in data["players"]:
		p["history"] = []
		p["apples"] = 0
	data["relay_best"] = 0
	data["reset"] = RESET
	save()


func _merge(d: Dictionary) -> void:
	data["reset"] = int(d.get("reset", 0))
	data["layout"] = int(d.get("layout", 1))
	data["relay_best"] = int(d.get("relay_best", 0))
	var st: Variant = d.get("settings", {})
	if st is Dictionary:
		for k in st:
			data["settings"][k] = st[k]
	var ps: Variant = d.get("players", [])
	if ps is Array:
		for i in mini(ps.size(), Players.count()):
			var src: Dictionary = ps[i]
			var dst: Dictionary = data["players"][i]
			for k in src:
				dst[k] = src[k]
			for k in ["stats", "daily", "equipped", "stars"]:
				if not dst.has(k) or not dst[k] is Dictionary:
					dst[k] = {}
			dst["history"] = _clean_history(dst["history"])


func _migrate_v2(d: Dictionary) -> void:
	data["settings"]["music"] = bool(d.get("music", true))
	for i in Players.count():
		var arr: Variant = d.get("h%d" % i, [])
		data["players"][i]["history"] = _clean_history(arr)


func _clean_history(arr: Variant) -> Array:
	var clean: Array = []
	if arr is Array:
		for e in arr:
			if e is Array and e.size() >= 2:
				clean.append([int(e[0]), str(e[1]), int(e[2]) if e.size() > 2 else 1])
	return clean


func save() -> void:
	if not enabled:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))


# ------------------------------------------------------------------ configuracoes

func get_setting(key: String, default: Variant) -> Variant:
	return data["settings"].get(key, default)


func set_setting(key: String, value: Variant) -> void:
	data["settings"][key] = value
	save()


# ---------------------------------------------------------------------- perfis

func player(i: int) -> Dictionary:
	return data["players"][i]


func history(i: int) -> Array:
	return data["players"][i]["history"]


## Registra uma partida. Devolve true se bateu o recorde anterior.
func add_game(i: int, score: int, phase: int) -> bool:
	var was_record := score > best(i)
	var h := history(i)
	h.append([score, Time.get_date_string_from_system(), phase])
	if h.size() > HISTORY_MAX:
		h.pop_front()
	save()
	return was_record


func best(i: int) -> int:
	var m := 0
	for e in history(i):
		m = maxi(m, int(e[0]))
	return m


func best_phase(i: int) -> int:
	var m := 1
	for e in history(i):
		m = maxi(m, int(e[2]))
	return m


func best_today(i: int) -> int:
	var today := Time.get_date_string_from_system()
	var m := 0
	for e in history(i):
		if str(e[1]) == today:
			m = maxi(m, int(e[0]))
	return m


func recent(i: int, n: int) -> Array:
	var h := history(i)
	return h.slice(maxi(0, h.size() - n))


func apples(i: int) -> int:
	return int(data["players"][i]["apples"])


func add_apples(i: int, n: int) -> void:
	data["players"][i]["apples"] = apples(i) + n


func stat(i: int, key: String) -> int:
	return int(data["players"][i]["stats"].get(key, 0))


func add_stat(i: int, key: String, n: int = 1) -> void:
	var st: Dictionary = data["players"][i]["stats"]
	st[key] = int(st.get(key, 0)) + n


func spend_apples(i: int, n: int) -> bool:
	if apples(i) < n:
		return false
	data["players"][i]["apples"] = apples(i) - n
	save()
	return true


func owns(i: int, id: String) -> bool:
	return id in data["players"][i]["costumes"]


func equipped(i: int, slot: String) -> String:
	return str(data["players"][i]["equipped"].get(slot, ""))


func set_equipped(i: int, slot: String, id: String) -> void:
	data["players"][i]["equipped"][slot] = id
	save()


## Colecao de figurinhas
func has_sticker(i: int, id: String) -> bool:
	return id in data["players"][i]["stickers"]


func add_sticker(i: int, id: String) -> void:
	if not has_sticker(i, id):
		data["players"][i]["stickers"].append(id)
		save()


# ------------------------------------------------------------------- aventura

## Nivel escolhido: 0 facil, 1 normal, 2 dificil. Sem escolha, o mais novo comeca no facil e os outros no dificil.
func level(i: int) -> int:
	var usual := 0 if float(Players.LIST[i]["ease"]) < 0.8 else 2
	if data.is_empty():   # a cena principal se monta antes de o save carregar
		return usual
	return clampi(int(data["players"][i].get("level", usual)), 0, 2)


func set_level(i: int, lv: int) -> void:
	data["players"][i]["level"] = lv
	save()


## Melhor nivel em que a fase foi vencida: 0 nunca, 1 bronze, 2 prata, 3 ouro.
func medal(i: int, phase: int) -> int:
	return int(data["players"][i].get("medals", {}).get(str(phase), 0))


func add_medal(i: int, phase: int, lv: int) -> void:
	var m: Dictionary = data["players"][i].get("medals", {})
	m[str(phase)] = maxi(int(m.get(str(phase), 0)), lv + 1)
	data["players"][i]["medals"] = m


## Quantos mundos a crianca pode escolher no mapa (1 a 4). Quem ja venceu o Golem antes do 4o mundo existir tambem entra nele.
func worlds_open(i: int) -> int:
	var w := int(data["players"][i].get("world", 0)) + 1
	for k in range(1, Worlds.COUNT):   # quem venceu a ultima fase de um mundo entra no seguinte, mesmo os novos
		if phase_stars(i, Worlds.first_of(k) - 1) & 1 != 0:
			w = maxi(w, k + 1)
	return clampi(w, 1, Worlds.COUNT)


func open_world(i: int, w: int) -> void:
	data["players"][i]["world"] = maxi(int(data["players"][i].get("world", 0)), mini(w, Worlds.COUNT - 1))


## Estrelas da missao de cada fase, em bits: 1 chegou ao fim | 2 juntou as macas | 4 nao bateu.
func phase_stars(i: int, phase: int) -> int:
	return int(data["players"][i]["stars"].get(str(phase), 0))


func star_count(i: int, phase: int) -> int:
	var b := phase_stars(i, phase)
	return (b & 1) + ((b >> 1) & 1) + ((b >> 2) & 1)


func add_phase_stars(i: int, phase: int, bits: int) -> void:
	data["players"][i]["stars"][str(phase)] = phase_stars(i, phase) | bits
	save()


func total_stars(i: int) -> int:
	var n := 0
	for k in data["players"][i]["stars"]:
		n += star_count(i, int(k))
	return n


func wins(i: int) -> int:
	return int(data["players"][i].get("wins", 0))


## Ajuste automatico de dificuldade (0.8 mais facil .. 1.45 mais dificil).
func skill(i: int) -> float:
	return clampf(float(data["players"][i].get("skill", 1.0)), 0.8, 1.45)


func add_skill(i: int, d: float) -> void:
	data["players"][i]["skill"] = clampf(skill(i) + d, 0.8, 1.45)
