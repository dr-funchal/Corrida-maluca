extends RefCounted
## Desafios do dia. Um por dia (muda com a data), igual para todos. 'stat' = estatistica da corrida (ver Progress).
## {n} no texto vira a meta.

const REWARD := 40   # macas ao cumprir

const LIST := [
	{"text": "Pegue {n} maçãs numa corrida", "stat": "apples", "goal": 30},
	{"text": "Chegue à fase {n}", "stat": "phase", "goal": 3},
	{"text": "Pegue {n} estrelas", "stat": "stars", "goal": 2},
	{"text": "Faça combo x{n}", "stat": "max_combo", "goal": 3},
	{"text": "Destrua {n} obstáculos com o superpoder", "stat": "smashes", "goal": 4},
	{"text": "Pule {n} vezes", "stat": "jumps", "goal": 40},
	{"text": "Chegue à fase {n} sem bater", "stat": "clean_phase", "goal": 2},
	{"text": "Pegue {n} corações e escudos", "stat": "helpers", "goal": 3},
	{"text": "Derrote {n} chefe", "stat": "bosses", "goal": 1},
]


static func today_index() -> int:
	var d := Time.get_date_dict_from_system()
	return (int(d["year"]) * 372 + int(d["month"]) * 31 + int(d["day"])) % LIST.size()


static func today() -> Dictionary:
	return LIST[today_index()]


static func today_text() -> String:
	var q: Dictionary = today()
	return str(q["text"]).replace("{n}", str(q["goal"]))


## Semente do dia (a mesma sequencia de obstaculos para todos).
static func today_seed() -> int:
	var d := Time.get_date_dict_from_system()
	return int(d["year"]) * 10000 + int(d["month"]) * 100 + int(d["day"])
