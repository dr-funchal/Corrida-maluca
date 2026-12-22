extends RefCounted
## Criancas que jogam. A dificuldade de cada uma fica aqui (valores usados por RunConfig).
## speed: velocidade da corrida | lives: vidas iniciais | ease: ritmo dos desafios novos (menor = mais devagar)
## hit: tamanho da colisao do heroi (menor = mais perdoador) | invul: protecao depois de bater (s)
## front: true se a imagem parada olha de frente para a camera (para encaixar oculos e asas)
## prefix: prefixo dos arquivos em personagens/

## level: desafio (1.0 normal, 1.15 mais dificil); o ajuste automatico muda a partir dai
const LIST := [
	{"id": "player1", "name": "Player 1", "prefix": "p1", "color": Color(0.30, 0.58, 1.0),
	 "speed": 0.80, "lives": 5, "ease": 0.55, "hit": 0.75, "invul": 2.6},
	{"id": "player2", "name": "Player 2", "prefix": "p2", "color": Color(0.88, 0.32, 0.78),
	 "speed": 1.0, "lives": 3, "ease": 1.0, "level": 1.15, "hit": 1.0, "invul": 1.7},
	{"id": "player3", "name": "Player 3", "prefix": "p3", "color": Color(0.85, 0.22, 0.25),
	 "speed": 1.0, "lives": 3, "ease": 1.0, "level": 1.15, "hit": 1.0, "invul": 1.7},
	{"id": "player4", "name": "Player 4", "prefix": "p4", "color": Color(0.25, 0.78, 0.40),
	 "speed": 1.0, "lives": 3, "ease": 1.0, "level": 1.15, "hit": 1.0, "invul": 1.7},
]
const HERO_SCALE := 0.69   # escala do sprite do heroi no jogo


static func count() -> int:
	return LIST.size()


static func name_of(i: int) -> String:
	return LIST[i]["name"]


static func color_of(i: int) -> Color:
	return LIST[i]["color"]


static func hero_scale(i: int) -> float:
	return float(LIST[i].get("hero_scale", HERO_SCALE))
