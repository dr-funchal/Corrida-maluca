extends Node
## Progresso (autoload "Progress"): estatisticas da corrida, figurinhas, desafio do dia e macas.
## So escuta Events; o jogo nao precisa saber das regras de cada conquista (ver data/achievements.gd).

const Achievements = preload("res://data/achievements.gd")
const Quests = preload("res://data/quests.gd")
const Players = preload("res://data/players.gd")

var player := 0
var mode := "normal"          # normal | practice | relay | daily
var run: Dictionary = {}
var _quest_done_now := false
var _mounted := false


func _ready() -> void:
	var e := Events
	e.run_started.connect(_on_run_started)
	e.run_ended.connect(_on_run_ended)
	e.apple_collected.connect(_on_apple)
	e.heart_collected.connect(func() -> void: _add("hearts"); _add("helpers"); _check())
	e.shield_collected.connect(func() -> void: _add("shields"); _add("helpers"); _check())
	e.shield_broken.connect(func() -> void: _add("shield_saves"); _check())
	e.star_started.connect(func() -> void: _add("stars"); _check())
	e.hit_taken.connect(func(_l: int) -> void: _add("hits"))
	e.obstacle_smashed.connect(func() -> void: _add("smashes"); _check())
	e.hero_jumped.connect(func() -> void: _add("jumps"); _check_quest())
	e.phase_changed.connect(_on_phase)
	e.boss_defeated.connect(func() -> void: _add("bosses"); _check())
	e.phase_cleared.connect(func(p: int) -> void:
		if p % 5 == 4:
			_add("worlds")
		_check())
	e.game_won.connect(func(_p: int) -> void: _add("wins"); _check())
	e.helper_gained.connect(func(_k: String) -> void: _add("helpers"); _check())
	e.purchase_made.connect(func(p: int) -> void: Save.add_stat(p, "purchases"); _check_player(p))


func _new_run() -> Dictionary:
	return {"apples": 0, "stars": 0, "shields": 0, "hearts": 0, "helpers": 0, "hits": 0, "smashes": 0,
		"max_combo": 1, "phase": 1, "bosses": 0, "jumps": 0, "shield_saves": 0, "clean_phase": 1, "worlds": 0, "wins": 0}


func _add(key: String, n: int = 1) -> void:
	run[key] = int(run.get(key, 0)) + n


func _on_run_started(p: int) -> void:
	player = p
	run = _new_run()
	_quest_done_now = false


func set_mounted(on: bool) -> void:
	_mounted = on


func _on_apple(combo: int) -> void:
	_add("apples")
	run["max_combo"] = maxi(int(run["max_combo"]), combo)
	_check_quest()
	if int(run["apples"]) % 10 == 0:
		_check()


func _on_phase(ph: int, _b: int) -> void:
	run["phase"] = maxi(int(run["phase"]), ph + 1)
	if int(run["hits"]) == 0:
		run["clean_phase"] = int(run["phase"])
	_check()
	_check_quest()


func _on_run_ended(summary: Dictionary) -> void:
	bank(summary)


## Guarda as macas e estatisticas da corrida (fim de jogo ou saida pelo Voltar).
func bank(summary: Dictionary) -> void:
	if run.is_empty() or not Save.enabled:
		return
	var p: int = summary.get("player", player)
	if mode == "practice":
		return
	# macas ganhas viram moeda; estatisticas viram historico
	Save.add_apples(p, int(run["apples"]))
	for k in ["apples", "stars", "smashes", "bosses"]:
		Save.add_stat(p, k, int(run.get(k, 0)))
	Save.add_stat(p, "runs")
	if bool(summary.get("new_record", false)):
		Save.add_stat(p, "records")
	if _mounted:
		Save.add_stat(p, "mounted_runs")
	run = {}
	_check_player(p)
	Save.save()


## Valor atual de uma estatistica (soma historico e corrida quando e "life").
func value(p: int, scope: String, stat: String) -> int:
	if scope == "life":
		return Save.stat(p, stat) + (int(run.get(stat, 0)) if p == player and mode != "practice" else 0) + (1 if stat == "mounted_runs" and _mounted and p == player and mode != "practice" else 0)
	if scope == "adventure":
		return Save.total_stars(p)
	return int(run.get(stat, 0)) if p == player else 0


func _check() -> void:
	if mode == "practice":
		return
	_check_player(player)
	_check_quest()


func _check_player(p: int) -> void:
	if not Save.enabled or mode == "practice":
		return
	for a in Achievements.LIST:
		if Save.has_sticker(p, a["id"]):
			continue
		if value(p, a["scope"], a["stat"]) >= int(a["goal"]):
			Save.add_sticker(p, a["id"])
			Events.sticker_unlocked.emit(a["id"], p)


# --------------------------------------------------------------- desafio do dia

func quest_done_today(p: int) -> bool:
	var d: Dictionary = Save.player(p)["daily"]
	return str(d.get("date", "")) == Time.get_date_string_from_system() and bool(d.get("done", false))


func _check_quest() -> void:
	if mode != "daily" or _quest_done_now or not Save.enabled or quest_done_today(player):
		return
	var q: Dictionary = Quests.today()
	if int(run.get(q["stat"], 0)) >= int(q["goal"]):
		_quest_done_now = true
		Save.player(player)["daily"] = {"date": Time.get_date_string_from_system(), "done": true}
		Save.add_apples(player, Quests.REWARD)
		Save.add_stat(player, "dailies")
		Events.quest_completed.emit(player)
		_check_player(player)
		Save.save()


func quest_progress() -> int:
	var q: Dictionary = Quests.today()
	return mini(int(run.get(q["stat"], 0)), int(q["goal"]))


## Maçãs da corrida perdidas ao bater (as que escapam podem ser pegas de volta).
func lose_apples(n: int) -> void:
	run["apples"] = maxi(0, int(run.get("apples", 0)) - n)


func add_run_apples(n: int) -> void:
	run["apples"] = int(run.get("apples", 0)) + n
