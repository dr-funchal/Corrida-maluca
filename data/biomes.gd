extends RefCounted
## Cenarios (biomas): nome, paleta de cores, decoracao e obstaculos de cada um.
## Para criar um cenario novo basta acrescentar uma entrada em LIST (e uma musica em audio/).
## "tree": 0 arvore, 1 palmeira, 2 pinheiro nevado, 3 pirulito, 4 cristais
## "decor": 0 flores, 1 areia, 2 neve, 3 granulado, 4 crateras

const LIST := [
	{"name": "Campo", "sky_top": Color("5fb1e1"), "sky_bot": Color("dff4ff"), "far": Color(0.66, 0.80, 0.95), "mid": Color(0.47, 0.80, 0.46),
	 "tree": 0, "tree_col": Color(0.30, 0.66, 0.34), "g_top": Color(0.36, 0.74, 0.30), "g_hi": Color(0.52, 0.86, 0.38), "g_dirt": Color(0.58, 0.40, 0.25),
	 "g_dark": Color(0.49, 0.33, 0.20), "tuft": Color(0.44, 0.82, 0.34), "decor": 0, "cloud": Color(1, 1, 1, 0.95), "obstacles": ["rock", "mushroom", "log", "fardo"]},
	{"name": "Deserto", "sky_top": Color("e3a095"), "sky_bot": Color("ffe7c0"), "far": Color(0.93, 0.72, 0.52), "mid": Color(0.96, 0.80, 0.48),
	 "tree": 1, "tree_col": Color(0.30, 0.62, 0.30), "g_top": Color(0.93, 0.78, 0.42), "g_hi": Color(0.98, 0.88, 0.58), "g_dirt": Color(0.85, 0.64, 0.30),
	 "g_dark": Color(0.74, 0.52, 0.22), "tuft": Color(0.80, 0.62, 0.28), "decor": 1, "cloud": Color(1, 0.98, 0.92, 0.9), "obstacles": ["cactus", "rock_sand", "vaso", "caveira"]},
	{"name": "Neve", "sky_top": Color("6781bf"), "sky_bot": Color("e8dcf4"), "far": Color(0.78, 0.86, 0.95), "mid": Color(0.93, 0.97, 1.0),
	 "tree": 2, "tree_col": Color(0.22, 0.52, 0.40), "g_top": Color(0.96, 0.98, 1.0), "g_hi": Color(1, 1, 1), "g_dirt": Color(0.72, 0.83, 0.93),
	 "g_dark": Color(0.62, 0.74, 0.86), "tuft": Color(0.85, 0.92, 0.98), "decor": 2, "cloud": Color(1, 1, 1, 0.95), "obstacles": ["snowman", "rock_ice", "presentes", "treno_neve"]},
	{"name": "Doces", "sky_top": Color("88c8e3"), "sky_bot": Color("fff0f8"), "far": Color(0.85, 0.70, 1.0), "mid": Color(1.0, 0.72, 0.85),
	 "tree": 3, "tree_col": Color(1.0, 0.45, 0.70), "g_top": Color(1.0, 0.55, 0.78), "g_hi": Color(1.0, 0.76, 0.88), "g_dirt": Color(0.55, 0.34, 0.26),
	 "g_dark": Color(0.43, 0.26, 0.20), "tuft": Color(1.0, 0.68, 0.84), "decor": 3, "cloud": Color(1.0, 0.92, 0.97, 0.95), "obstacles": ["lollipop", "cupcake", "gelatina", "rosquinha"]},
	{"name": "Espaço", "sky_top": Color("0f1533"), "sky_bot": Color("2d1c62"), "far": Color(0.25, 0.20, 0.52), "mid": Color(0.38, 0.32, 0.68),
	 "tree": 4, "tree_col": Color(0.45, 0.95, 1.0), "g_top": Color(0.55, 0.58, 0.70), "g_hi": Color(0.72, 0.75, 0.86), "g_dirt": Color(0.36, 0.38, 0.52),
	 "g_dark": Color(0.27, 0.28, 0.40), "tuft": Color(0.62, 0.65, 0.78), "decor": 4, "cloud": Color(0.8, 0.7, 1.0, 0.5), "obstacles": ["alien", "rock_moon", "crystal", "robo"]},
	# 4o mundo (imagens 3D em cenarios/; ver SCENES em game/world.gd)
	{"name": "Restaurante", "sky_top": Color("4aa8f0"), "sky_bot": Color("fff3d6"), "far": Color(1.00, 0.86, 0.66), "mid": Color(0.98, 0.74, 0.50),
	 "tree": 5, "tree_col": Color(0.98, 0.74, 0.50), "g_top": Color(0.98, 0.96, 0.92), "g_hi": Color(1.00, 1.00, 1.00), "g_dirt": Color(0.78, 0.52, 0.36),
	 "g_dark": Color(0.66, 0.42, 0.28), "tuft": Color(1.00, 1.00, 1.00), "decor": 5, "cloud": Color(1.00, 0.97, 0.92, 0.95), "obstacles": ["burger", "soda", "pizza"]},
	{"name": "Amazônia", "sky_top": Color("36b3c9"), "sky_bot": Color("e2fbd2"), "far": Color(0.42, 0.72, 0.60), "mid": Color(0.18, 0.56, 0.32),
	 "tree": 6, "tree_col": Color(0.18, 0.56, 0.32), "g_top": Color(0.20, 0.60, 0.28), "g_hi": Color(0.38, 0.78, 0.36), "g_dirt": Color(0.46, 0.30, 0.20),
	 "g_dark": Color(0.36, 0.22, 0.15), "tuft": Color(0.38, 0.78, 0.36), "decor": 6, "cloud": Color(1.00, 1.00, 1.00, 0.85), "obstacles": ["jaguar", "anaconda", "frog", "croc"]},
	{"name": "China Antiga", "sky_top": Color("4fa3e0"), "sky_bot": Color("ffe9c0"), "far": Color(0.80, 0.72, 0.80), "mid": Color(0.56, 0.74, 0.56),
	 "tree": 7, "tree_col": Color(0.56, 0.74, 0.56), "g_top": Color(0.80, 0.74, 0.68), "g_hi": Color(0.93, 0.88, 0.80), "g_dirt": Color(0.62, 0.46, 0.42),
	 "g_dark": Color(0.50, 0.36, 0.34), "tuft": Color(0.93, 0.88, 0.80), "decor": 7, "cloud": Color(1.00, 0.93, 0.88, 0.90), "obstacles": ["panda", "bao", "lion", "lantern"]},
	{"name": "Reino Mágico", "sky_top": Color("3f74ec"), "sky_bot": Color("ffd9f2"), "far": Color(0.80, 0.74, 1.00), "mid": Color(0.70, 0.66, 0.96),
	 "tree": 8, "tree_col": Color(0.70, 0.66, 0.96), "g_top": Color(0.74, 0.58, 0.94), "g_hi": Color(0.90, 0.78, 1.00), "g_dirt": Color(0.52, 0.38, 0.72),
	 "g_dark": Color(0.42, 0.30, 0.60), "tuft": Color(0.90, 0.78, 1.00), "decor": 8, "cloud": Color(1.00, 0.93, 1.00, 0.95), "obstacles": ["hat", "pumpkin", "teacup", "lamp"]},
	{"name": "França Encantada", "sky_top": Color("5d6fd0"), "sky_bot": Color("ffd3b8"), "far": Color(0.74, 0.68, 0.84), "mid": Color(0.44, 0.62, 0.50),
	 "tree": 9, "tree_col": Color(0.44, 0.62, 0.50), "g_top": Color(0.66, 0.62, 0.70), "g_hi": Color(0.82, 0.78, 0.86), "g_dirt": Color(0.46, 0.42, 0.54),
	 "g_dark": Color(0.36, 0.32, 0.44), "tuft": Color(0.82, 0.78, 0.86), "decor": 9, "cloud": Color(1.00, 0.90, 0.88, 0.90), "obstacles": ["clock", "candle", "teapot", "rose"]},
	# fases 12 a 14 (uma folha de imagens cada; ver tools/preparar_folha.gd)
	{"name": "Mansão do Susto", "sky_top": Color("0d0a1c"), "sky_bot": Color("2c2248"), "far": Color(0.17, 0.13, 0.28), "mid": Color(0.24, 0.17, 0.33),
	 "tree": 10, "tree_col": Color(0.24, 0.17, 0.33), "g_top": Color(0.40, 0.27, 0.26), "g_hi": Color(0.52, 0.36, 0.32), "g_dirt": Color(0.26, 0.16, 0.19),
	 "g_dark": Color(0.18, 0.11, 0.15), "tuft": Color(0.40, 0.27, 0.26), "decor": 10, "cloud": Color(0.4, 0.35, 0.5, 0.0), "obstacles": ["bau", "mao", "caixa"]},
	{"name": "Reino do Inverno", "sky_top": Color("12205e"), "sky_bot": Color("b48ae0"), "far": Color(0.45, 0.52, 0.85), "mid": Color(0.70, 0.78, 0.98),
	 "tree": 11, "tree_col": Color(0.70, 0.78, 0.98), "g_top": Color(0.90, 0.92, 1.0), "g_hi": Color(1, 1, 1), "g_dirt": Color(0.35, 0.70, 0.88),
	 "g_dark": Color(0.25, 0.55, 0.78), "tuft": Color(0.90, 0.92, 1.0), "decor": 11, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["ourico", "treno", "pinguins"]},
	{"name": "Cidade do Outro Lado", "sky_top": Color("06303a"), "sky_bot": Color("2a8f8c"), "far": Color(0.20, 0.45, 0.50), "mid": Color(0.45, 0.30, 0.45),
	 "tree": 12, "tree_col": Color(0.45, 0.30, 0.45), "g_top": Color(0.55, 0.48, 0.62), "g_hi": Color(0.68, 0.60, 0.74), "g_dirt": Color(0.30, 0.22, 0.32),
	 "g_dark": Color(0.22, 0.15, 0.25), "tuft": Color(0.55, 0.48, 0.62), "decor": 12, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["fliperama", "triciclo", "poste"]},
	{"name": "Ilha dos Piratas", "sky_top": Color("3fa9f0"), "sky_bot": Color("dff6ff"), "far": Color("8fd0e8"), "mid": Color("48b0a0"),
	 "tree": 6, "tree_col": Color("48b0a0"), "g_top": Color("f2d08a"), "g_hi": Color("fbe6b0"), "g_dirt": Color("c9975a"),
	 "g_dark": Color("a87840"), "tuft": Color("e8c070"), "decor": 1, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["barril", "bautesouro", "ancora", "balas", "carangueijo"]},
	{"name": "Fundo do Mar", "sky_top": Color("0b6fb8"), "sky_bot": Color("7fe0f0"), "far": Color("3a9cc8"), "mid": Color("2a7fa8"),
	 "tree": 6, "tree_col": Color("2a7fa8"), "g_top": Color("e8d6a0"), "g_hi": Color("f6e8c0"), "g_dirt": Color("b89a68"),
	 "g_dark": Color("9a7e50"), "tuft": Color("d8c488"), "decor": 1, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["ostra", "coral", "ourico_mar", "eremita"]},
	{"name": "Terra dos Dinossauros", "sky_top": Color("58b8e8"), "sky_bot": Color("ffe9c0"), "far": Color("8fbf9a"), "mid": Color("3f9a4a"),
	 "tree": 6, "tree_col": Color("3f9a4a"), "g_top": Color("7aa83c"), "g_hi": Color("9cc850"), "g_dirt": Color("7a5030"),
	 "g_dark": Color("5e3c24"), "tuft": Color("8cbc46"), "decor": 6, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["tronco", "ovo", "ninho", "pedralava", "planta"]},
	{"name": "Templo Perdido", "sky_top": Color("5ab4d8"), "sky_bot": Color("fff0c0"), "far": Color("9fc090"), "mid": Color("4a8a48"),
	 "tree": 6, "tree_col": Color("4a8a48"), "g_top": Color("c8b47c"), "g_hi": Color("e0cf9c"), "g_dirt": Color("8a7450"),
	 "g_dark": Color("6c5a3c"), "tuft": Color("b8a468"), "decor": 6, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["pedrarolante", "coluna", "vaso_antigo", "cobra", "tocha"]},
	{"name": "São Paulo: Centro", "sky_top": Color("3f9ae0"), "sky_bot": Color("dff0ff"), "far": Color("a8c8e8"), "mid": Color("70a878"),
	 "tree": 6, "tree_col": Color("70a878"), "g_top": Color("d8a8a0"), "g_hi": Color("ecc8c0"), "g_dirt": Color("8a7a78"),
	 "g_dark": Color("6c5e5c"), "tuft": Color("ecc8c0"), "decor": 9, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["banca", "pipoca", "hidrante"]},
	{"name": "Avenida Paulista", "sky_top": Color("3f9ae0"), "sky_bot": Color("dff0ff"), "far": Color("a8c8e8"), "mid": Color("70a878"),
	 "tree": 6, "tree_col": Color("70a878"), "g_top": Color("8a8e98"), "g_hi": Color("c8ccd4"), "g_dirt": Color("5a5e68"),
	 "g_dark": Color("44474f"), "tuft": Color("c8ccd4"), "decor": 9, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["cone", "motoboy", "onibus"]},
	{"name": "Salvador", "sky_top": Color("2f9ae8"), "sky_bot": Color("d0f4ff"), "far": Color("a8c8e8"), "mid": Color("70a878"),
	 "tree": 6, "tree_col": Color("70a878"), "g_top": Color("c8a880"), "g_hi": Color("e4c8a0"), "g_dirt": Color("8a6a4c"),
	 "g_dark": Color("6e5238"), "tuft": Color("e4c8a0"), "decor": 9, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["tambor", "acaraje", "coco"]},
	{"name": "Paris", "sky_top": Color("5aa0e0"), "sky_bot": Color("f4ecff"), "far": Color("a8c8e8"), "mid": Color("70a878"),
	 "tree": 6, "tree_col": Color("70a878"), "g_top": Color("b8aca8"), "g_hi": Color("dcd2cc"), "g_dirt": Color("7a6e72"),
	 "g_dark": Color("5e545a"), "tuft": Color("dcd2cc"), "decor": 9, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["mesinha", "baguetes", "tonel"]},
	{"name": "Roma", "sky_top": Color("48a0e0"), "sky_bot": Color("fff0d0"), "far": Color("a8c8e8"), "mid": Color("70a878"),
	 "tree": 6, "tree_col": Color("70a878"), "g_top": Color("c8a878"), "g_hi": Color("e6cc9c"), "g_dirt": Color("8a6c48"),
	 "g_dark": Color("6c5234"), "tuft": Color("e6cc9c"), "decor": 9, "cloud": Color(1, 1, 1, 0.0), "obstacles": ["coluna_caida", "anfora", "pizza_carro"]}
]
const MANSION := 10
const WINTER := 11
const CITY := 12
const PIRATES := 13   # 5o mundo: a Expedicao (fases 21 a 24)
const SEA := 14
const DINOS := 15
const TEMPLE := 16
const CENTRO := 17   # 6o mundo: as cidades (fases 25 a 29)
const PAULISTA := 18
const SALVADOR := 19
const PARIS := 20
const ROMA := 21
const OWN_LIGHT := [MANSION, WINTER, CITY]   # a imagem ja tem ceu e luz: sem sol, lua, nuvens e hora do dia


static func count() -> int:
	return LIST.size()


static func name_of(i: int) -> String:
	return LIST[i % count()]["name"]
