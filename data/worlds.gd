extends RefCounted
## Aventura: 5 mundos por tema, 22 fases sem cenario repetido.
## Vencer o chefao do ultimo mundo termina o jogo (tela de festa) e libera a corrida infinita.

const Biomes = preload("res://data/biomes.gd")
const Niveis = preload("res://data/niveis.gd")
## cenario de cada fase
const BIOMES := [0, 1, 2, 3, 4,   5, 7, 9, 8, 11,   6, 15, 16, 13, 14,   10, 12,   17, 18, 19, 20, 21]
## fases com chefao -> indice em data/bosses.gd
const BOSS := {4: 0, 7: 3, 9: 2, 11: 6, 12: 7, 13: 4, 14: 5, 16: 1, 17: 8, 18: 9, 19: 10, 20: 11, 21: 12}
const COUNT := 5
## primeira fase de cada mundo
const FIRST := [0, 5, 10, 15, 17]
const CITIES := 17         # a partir daqui: o ultimo mundo, bem mais dificil
const PER_WORLD := 5       # tamanho do primeiro mundo (o da galinha)
const TOTAL := 22
const NAMES := ["Mundo da Galinha Maluca", "Terra das Histórias", "A Grande Expedição", "Noite do Susto", "Volta ao Mundo"]
## hora do dia em que cada mundo comeca (World.cycle): manha, por do sol e noite
const CYCLE := [0.10, 0.10, 0.10, 0.56, 0.20]
## novidade de cada cenario (texto do aviso)
const NEWS := ["Cuidado com os buracos!", "Lá vem a tempestade de areia!", "O gelo faz escorregar!", "Pise na gelatina para voar!", "Aqui os pulos são de astronauta!",
	"Pule no pudim para voar!", "Cuidado com o rio e o jacaré!", "Olha os fogos caindo do céu!", "Pó de fada: pulos bem altos!", "O salão encerado escorrega!", "Ligue a lanterna... tem alguém aí?", "Cuidado com a nevasca e o lago gelado!", "O que será que tem depois do portal?", "Barris rolando no convés!", "No fundo do mar o pulo é devagar!", "Cuidado com o tiranossauro!", "Cuidado com as pedras do templo!",
	"O guaxinim levou os cartões-postais!", "Pare no sinal vermelho!", "Olha os tambores de Salvador!", "Passeio por Paris!", "Cuidado com as colunas de Roma!"]


static func world_of(phase: int) -> int:
	for w in range(COUNT - 1, 0, -1):
		if phase >= FIRST[w]:
			return w
	return 0


static func first_of(w: int) -> int:
	return FIRST[w]


static func size_of(w: int) -> int:
	return (FIRST[w + 1] if w + 1 < COUNT else TOTAL) - FIRST[w]


static func last_of(w: int) -> int:
	return FIRST[w] + size_of(w) - 1


static func biome_of(phase: int) -> int:
	return BIOMES[phase]


## Duracao da fase em segundos. No chefao que fecha o mundo, e o tempo ate ele aparecer. No facil, menos.
static func length(phase: int, ease: float) -> float:
	var w := world_of(phase)
	var s := float([45.0, 60.0, 55.0, 65.0, 100.0][w])
	if phase >= CITIES:
		s = 100.0   # tres trechos, cada um mais apertado, e o chefao
	elif w != 2 and is_boss(phase) and phase == last_of(w):
		s = 24.0
	return s * 0.75 if ease < 0.8 else s


## Onde a corrida recomeca depois de perder: no chefao, na 3a fase do mundo ou na 1a.
static func checkpoint(phase: int) -> int:
	if is_boss(phase):
		return phase
	var first := first_of(world_of(phase))
	return first + (2 if phase - first >= 2 else 0)


static func is_boss(phase: int) -> bool:
	return BOSS.has(phase)


static func boss_of(phase: int) -> int:
	return int(BOSS.get(phase, 0))


## Macas para ganhar a estrela da maca; o nivel muda quantas.
static func apple_goal(phase: int, ease: float) -> int:
	var g := (25 if is_boss(phase) else 40) + 5 * world_of(phase)
	return int(float(g) * Niveis.APPLES[0 if ease < 0.8 else (1 if ease < 0.95 else 2)])
