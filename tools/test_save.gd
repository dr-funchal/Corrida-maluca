extends SceneTree
## Confere que um save antigo (sem os campos da aventura) abre sem perder nada. Nao grava no disco.

func _init() -> void:
	await process_frame
	var Save = root.get_node("/root/Save")
	Save.enabled = false
	var old := {"v": 3, "settings": {}, "players": [{"history": [[560, "2026-12-22", 4]], "apples": 77, "costumes": ["crown"], "equipped": {}, "stickers": ["first_star"], "daily": {}, "stats": {"runs": 5}}]}
	Save.data = Save._defaults()
	Save._merge(JSON.parse_string(JSON.stringify(old)))
	assert(Save.best(0) == 560 and Save.apples(0) == 77 and Save.has_sticker(0, "first_star"))
	print("antigo ok: recorde=", Save.best(0), " macas=", Save.apples(0), " mundos=", Save.worlds_open(0), " vitorias=", Save.wins(0))
	Save.add_phase_stars(0, 4, 5)
	Save.open_world(0, 1)
	Save.add_skill(0, -0.5)
	Save.player(0)["wins"] = 1
	var again = JSON.parse_string(JSON.stringify(Save.data))
	Save.data = Save._defaults()
	Save._merge(again)
	print("novo ok: estrelas=", Save.total_stars(0), " mundos=", Save.worlds_open(0), " ajuste=", Save.skill(0), " vitorias=", Save.wins(0), " outro jogador=", Save.worlds_open(1))
	quit()
