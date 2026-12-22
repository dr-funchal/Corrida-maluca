extends SceneTree
## Teste do Progress: simula eventos e confere maçãs, figurinhas e desafio do dia.
## ATENCAO: grava no save.json do usuario. Use tools/testar_progresso.sh (faz copia e restaura).

func _init() -> void:
	await process_frame
	var Quests = load("res://data/quests.gd")
	var Save = root.get_node("/root/Save")
	var Events = root.get_node("/root/Events")
	var Progress = root.get_node("/root/Progress")
	Save.enabled = true
	var p := 0
	var before: int = Save.apples(p)
	Events.run_started.emit(p)
	Progress.mode = "daily"
	var q: Dictionary = Quests.today()
	print("desafio de hoje: ", Quests.today_text(), " stat=", q["stat"], " goal=", q["goal"])
	# simula uma corrida generosa
	for i in 60:
		Events.apple_collected.emit(1 + i / 10)
	Events.star_started.emit()
	Events.phase_changed.emit(1, 1)
	Events.phase_changed.emit(2, 2)
	for i in 50:
		Events.hero_jumped.emit()
	Events.heart_collected.emit()
	Events.shield_collected.emit()
	Events.boss_defeated.emit()
	for i in 5:
		Events.obstacle_smashed.emit()
	print("run: ", Progress.run)
	Events.run_ended.emit({"player": p, "score": 500, "phase": 3, "new_record": true})
	print("macas: antes=", before, " depois=", Save.apples(p), " (esperado +", 60 + (Quests.REWARD if Progress.quest_done_today(p) else 0), ")")
	print("figurinhas: ", Save.player(p)["stickers"])
	# --- migracao de um save v3 antigo (sem os campos novos)
	var old := {"v": 3, "settings": {}, "players": [{"history": [[10, "2020-01-01", 1]], "apples": 5, "costumes": [], "equipped": {}, "stickers": [], "daily": {}}]}
	Save._merge(old)
	print("migracao: stats=", Save.player(0)["stats"], " apples=", Save.apples(0))
	# --- guarda-roupa: comprar e equipar
	var W = load("res://screens/wardrobe.gd").new()
	root.add_child(W)
	W.setup()
	Save.player(0)["apples"] = 130
	W.open_for(0)
	W._on_ok({"id": "crown"})
	W._on_ok({"id": "glasses"})
	W._on_ok({"id": "orion"})
	print("loja: macas=", Save.apples(0), " tem coroa=", Save.owns(0, "crown"), " usando=", Save.equipped(0, "head"), " tem orion=", Save.owns(0, "orion"))
	print("desafio feito: ", Progress.quest_done_today(p), "  stats=", Save.player(p)["stats"])
	quit()
