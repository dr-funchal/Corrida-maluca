extends RefCounted
## Aventura: 4 mundos de 5 fases (uma por cenario; o 4o tem cenarios proprios). A 5a fase de cada mundo tem o chefao.
## Vencer o chefao do ultimo mundo termina o jogo (tela de festa) e libera a corrida infinita.

const Biomes = preload("res://data/biomes.gd")
## fases com cenario proprio no mundo da noite (no lugar do Deserto, da Neve e dos Doces repetidos)
const SPECIAL := {11: Biomes.MANSION, 12: Biomes.WINTER, 13: Biomes.CITY,
	20: Biomes.PIRATES, 21: Biomes.SEA, 22: Biomes.DINOS, 23: Biomes.TEMPLE,
	24: Biomes.CENTRO, 25: Biomes.PAULISTA, 26: Biomes.SALVADOR, 27: Biomes.PARIS, 28: Biomes.ROMA}
const COUNT := 6
## primeira fase de cada mundo (a Expedicao tem so 4 fases)
const FIRST := [0, 5, 10, 15, 20, 24]
const CITIES := 24         # a partir daqui: o 6o mundo, bem mais dificil
const PER_WORLD := 5
const EXPEDITION := 20      # a partir daqui: o 5o mundo, 4 fases, cada uma com o seu chefao
const TOTAL := 29
const NAMES := ["Mundo do Robô", "Mundo do Dragão", "Mundo do Golem", "Mundo da Magia", "A Grande Expedição", "Mundo das Cidades"]
## hora do dia em que cada fase comeca (World.cycle): manha, por do sol e noite
const CYCLE := [0.10, 0.42, 0.56, 0.10, 0.20, 0.20]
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


## Cenario da fase: os 3 primeiros mundos repetem os cenarios 0 a 4; o 4o usa 5 a 9.
static func biome_of(phase: int) -> int:
	if SPECIAL.has(phase):
		return SPECIAL[phase]
	return phase % PER_WORLD + (PER_WORLD if world_of(phase) == 3 else 0)


## Duracao da fase em segundos: cada mundo tem fases mais longas. Os menores correm um pouco menos.
## Nas fases de chefao, e o tempo ate ele aparecer.
static func length(phase: int, ease: float) -> float:
	var s := 24.0 if is_boss(phase) else float([45.0, 55.0, 65.0, 70.0, 60.0, 100.0][world_of(phase)])
	if phase >= CITIES:
		s = 100.0   # tres trechos, cada um mais apertado, e o chefao
	elif phase >= EXPEDITION:
		s = 55.0   # fase inteira e, no fim, o chefao
	return s * 0.75 if ease < 0.8 else s


## Onde a corrida recomeca depois de perder: no chefao, na 3a fase do mundo ou na 1a.
static func checkpoint(phase: int) -> int:
	if is_boss(phase):
		return phase
	return phase - phase % PER_WORLD + (2 if phase % PER_WORLD >= 2 else 0)


static func is_boss(phase: int) -> bool:
	return phase >= EXPEDITION or phase % PER_WORLD == PER_WORLD - 1


## Qual chefao a fase tem (indice em data/bosses.gd).
static func boss_of(phase: int) -> int:
	return 4 + phase - EXPEDITION if phase >= EXPEDITION else phase / PER_WORLD   # cidades: 8 a 12


## Macas para ganhar a estrela da maca. Criancas com ritmo mais lento (ease < 1) precisam de menos.
static func apple_goal(phase: int, ease: float) -> int:
	var g := (25 if is_boss(phase) else 40) + 5 * world_of(phase)
	return int(float(g) * 0.6) if ease < 0.8 else g
