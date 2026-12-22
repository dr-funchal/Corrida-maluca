extends RefCounted
## Figurinhas (conquistas). scope "run" = vale dentro de uma corrida; "life" = soma de todas as corridas.
## stat: apples, stars, shields, shield_saves, smashes, max_combo, phase, bosses, jumps, runs, dailies, mounted_runs, records, purchases
## icon: desenho em Art.sticker_icon()

const LIST := [
	{"id": "first_star", "name": "Primeira estrela", "desc": "Pegue uma estrela", "scope": "run", "stat": "stars", "goal": 1, "icon": "star"},
	{"id": "apples_50", "name": "50 maçãs", "desc": "Junte 50 maçãs", "scope": "life", "stat": "apples", "goal": 50, "icon": "apple"},
	{"id": "apples_500", "name": "500 maçãs", "desc": "Junte 500 maçãs", "scope": "life", "stat": "apples", "goal": 500, "icon": "apple"},
	{"id": "phase_2", "name": "Deserto", "desc": "Chegue à fase 2", "scope": "run", "stat": "phase", "goal": 2, "icon": "sun"},
	{"id": "phase_3", "name": "Neve", "desc": "Chegue à fase 3", "scope": "run", "stat": "phase", "goal": 3, "icon": "snow"},
	{"id": "phase_4", "name": "Doces", "desc": "Chegue à fase 4", "scope": "run", "stat": "phase", "goal": 4, "icon": "candy"},
	{"id": "phase_5", "name": "Espaço", "desc": "Chegue à fase 5", "scope": "run", "stat": "phase", "goal": 5, "icon": "rocket"},
	{"id": "cycle_2", "name": "Segunda volta", "desc": "Complete as 5 fases", "scope": "run", "stat": "phase", "goal": 6, "icon": "trophy"},
	{"id": "combo_4", "name": "Combo máximo", "desc": "Faça combo x4", "scope": "run", "stat": "max_combo", "goal": 4, "icon": "flame"},
	{"id": "shield_save", "name": "Escudo amigo", "desc": "Seja salvo pelo escudo", "scope": "run", "stat": "shield_saves", "goal": 1, "icon": "shield"},
	{"id": "smash_5", "name": "Super batedor", "desc": "Destrua 5 obstáculos com o superpoder", "scope": "life", "stat": "smashes", "goal": 5, "icon": "bolt"},
	{"id": "runs_10", "name": "10 corridas", "desc": "Jogue 10 partidas", "scope": "life", "stat": "runs", "goal": 10, "icon": "flag"},
	{"id": "boss_1", "name": "Caçador de chefes", "desc": "Derrote um chefe", "scope": "life", "stat": "bosses", "goal": 1, "icon": "crown"},
	{"id": "boss_5", "name": "Rei dos chefes", "desc": "Derrote 5 chefes", "scope": "life", "stat": "bosses", "goal": 5, "icon": "crown"},
	{"id": "daily_1", "name": "Desafio cumprido", "desc": "Complete o desafio do dia", "scope": "life", "stat": "dailies", "goal": 1, "icon": "calendar"},
	{"id": "mount_1", "name": "Cavaleiro", "desc": "Corra montado no Orion", "scope": "life", "stat": "mounted_runs", "goal": 1, "icon": "paw"},
	{"id": "record_1", "name": "Novo recorde", "desc": "Bata seu recorde", "scope": "life", "stat": "records", "goal": 1, "icon": "medal"},
	{"id": "shop_1", "name": "Estiloso", "desc": "Compre algo no guarda-roupa", "scope": "life", "stat": "purchases", "goal": 1, "icon": "hat"},
	{"id": "world_1", "name": "Mundo salvo", "desc": "Termine um mundo da aventura", "scope": "run", "stat": "worlds", "goal": 1, "icon": "flag"},
	{"id": "stars_20", "name": "20 estrelas", "desc": "Junte 20 estrelas das missões", "scope": "adventure", "stat": "stars", "goal": 20, "icon": "star"},
	{"id": "champion", "name": "Campeão", "desc": "Vença os 3 chefões e termine o jogo", "scope": "run", "stat": "wins", "goal": 1, "icon": "trophy"},
]
