extends SceneTree
## Confere a conversao das estrelas das 29 fases antigas para as 22 novas. Nao grava no disco.

func _init() -> void:
	await process_frame
	var Save = root.get_node("/root/Save")
	var Worlds = load("res://data/worlds.gd")
	Save.enabled = false
	Save.data = Save._defaults()
	# antigo: mundo 1 completo, fase 7 (Deserto repetido) com 7, fase 11 (Campo) com 2 bits, Mansao e uma cidade
	var old := {"v": 3, "settings": {}, "reset": 2, "players": [{"stars": {"0": 1, "1": 1, "2": 1, "3": 1, "4": 1, "6": 7, "10": 3, "11": 1, "24": 5}, "world": 2, "history": [], "apples": 3}]}
	Save._merge(JSON.parse_string(JSON.stringify(old)))
	assert(int(Save.data["layout"]) == 1)
	Save.convert_layout()
	assert(Save.phase_stars(0, 0) == 3, "Campo junta 1 e 3")
	assert(Save.phase_stars(0, 1) == 7, "Deserto junta 1 e 7")
	assert(Save.phase_stars(0, 15) == 1, "Mansao")
	assert(Save.phase_stars(0, 17) == 5, "Sao Paulo")
	assert(Save.apples(0) == 3 and Save.worlds_open(0) == 5)
	assert(Worlds.BIOMES.size() == Worlds.TOTAL)
	for b in Save.OLD_BIOMES:
		assert(Worlds.BIOMES.has(b), "cenario antigo sem fase nova: %d" % b)
	var seen := {}
	for b in Worlds.BIOMES:
		assert(not seen.has(b), "cenario repetido")
		seen[b] = true
	assert(Save.level(0) == 0 and Save.level(1) == 2)
	print("LAYOUT OK: estrelas=", Save.player(0)["stars"])
	quit()
