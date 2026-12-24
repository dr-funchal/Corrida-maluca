extends RefCounted
## Padroes de obstaculos. Entram na sorte quando a dificuldade (dphase/dtime) alcanca o minimo.
## "biomes" (opcional): so aparece nesses cenarios (0 Campo, 1 Deserto, 2 Neve, 3 Doces, 4 Espaco,
##   5 Restaurante, 6 Amazonia, 7 China Antiga, 8 Reino Magico, 9 Franca Encantada, 10 Mansao do Susto, 11 Reino do Inverno, 12 Cidade do Outro Lado).
## "min_world" (opcional): so a partir desse mundo da aventura (0 a 3).
## O codigo que cria cada padrao esta em game/director.gd (_spawn_pattern), pelo id.

const LIST := [
	{"id": "single", "min_phase": 0, "min_time": 0.0, "weight": 3.0},
	{"id": "bee", "min_phase": 0, "min_time": 6.0, "weight": 1.6},
	{"id": "hole", "min_phase": 0, "min_time": 5.0, "weight": 2.6, "biomes": [0, 6]},
	{"id": "ice", "min_phase": 0, "min_time": 0.0, "weight": 2.4, "biomes": [2, 9, 11]},
	{"id": "jelly", "min_phase": 0, "min_time": 0.0, "weight": 2.6, "biomes": [3, 5]},
	{"id": "twins", "min_phase": 0, "min_time": 12.0, "weight": 1.5},
	{"id": "sparrow", "min_phase": 0, "min_time": 16.0, "weight": 1.4},
	{"id": "roller", "min_phase": 0, "min_time": 20.0, "weight": 1.5},
	{"id": "hops", "min_phase": 1, "min_time": 0.0, "weight": 1.6},
	{"id": "eagle", "min_phase": 1, "min_time": 0.0, "weight": 1.2},
	{"id": "combo", "min_phase": 1, "min_time": 0.0, "weight": 1.4},
	{"id": "hopper", "min_phase": 1, "min_time": 0.0, "weight": 2.2, "biomes": [1, 3, 8, 10, 12]},
	{"id": "meteor", "min_phase": 0, "min_time": 18.0, "weight": 2.6, "biomes": [4, 7]},
	{"id": "zigzag", "min_phase": 2, "min_time": 0.0, "weight": 1.5},
	{"id": "flock", "min_phase": 2, "min_time": 0.0, "weight": 1.3},
	{"id": "diver", "min_phase": 2, "min_time": 0.0, "weight": 1.3},
	{"id": "swift", "min_phase": 3, "min_time": 0.0, "weight": 1.4},
	{"id": "gauntlet", "min_phase": 3, "min_time": 0.0, "weight": 1.3},
	# mundo 2
	{"id": "crossfire", "min_phase": 0, "min_time": 0.0, "weight": 2.0, "min_world": 1},
	{"id": "jumpduck", "min_phase": 0, "min_time": 0.0, "weight": 1.8, "min_world": 1},
	{"id": "diverbee", "min_phase": 0, "min_time": 0.0, "weight": 1.8, "min_world": 1},
	{"id": "holes", "min_phase": 0, "min_time": 0.0, "weight": 2.6, "biomes": [0, 6], "min_world": 1},
	# mundo 3
	{"id": "meteor_run", "min_phase": 0, "min_time": 0.0, "weight": 1.8, "biomes": [0, 1, 2, 3], "min_world": 2},
	{"id": "marathon", "min_phase": 0, "min_time": 0.0, "weight": 2.0, "min_world": 2},
	# cidades
	{"id": "sequencia", "min_phase": 0, "min_time": 0.0, "weight": 3.0, "min_world": 4},
	# movimentos novos: so entram para quem ja tem o movimento ("move")
	{"id": "vao", "min_phase": 0, "min_time": 8.0, "weight": 1.3, "move": "duplo", "biomes": [0, 1, 6, 15, 16]},
	{"id": "caixote", "min_phase": 0, "min_time": 4.0, "weight": 1.7, "move": "pisao"},
	{"id": "parede", "min_phase": 0, "min_time": 6.0, "weight": 1.5, "move": "arranca"},
]
