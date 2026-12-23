extends RefCounted
## Aventura: 4 mundos de 5 fases (uma por cenario; o 4o tem cenarios proprios). A 5a fase de cada mundo tem o chefao.
## Vencer o chefao do ultimo mundo termina o jogo (tela de festa) e libera a corrida infinita.

const Biomes = preload("res://data/biomes.gd")
## fases com cenario proprio no mundo da noite (no lugar do Deserto, da Neve e dos Doces repetidos)
const SPECIAL := {11: Biomes.MANSION, 12: Biomes.WINTER, 13: Biomes.CITY,
	20: Biomes.PIRATES, 21: Biomes.SEA, 22: Biomes.DINOS, 23: Biomes.TEMPLE}
const COUNT := 5
const PER_WORLD := 5
const EXPEDITION := 20      # a partir daqui: o 5o mundo, 4 fases, cada uma com o seu chefao
const TOTAL := 24
const NAMES := ["Mundo do Robô", "Mundo do Dragão", "Mundo do Golem", "Mundo da Magia", "A Grande Expedição"]
## hora do dia em que cada fase comeca (World.cycle): manha, por do sol e noite
const CYCLE := [0.10, 0.42, 0.56, 0.10, 0.20]
## novidade de cada cenario (texto do aviso)
const NEWS := ["Cuidado com os buracos!", "Lá vem a tempestade de areia!", "O gelo faz escorregar!", "Pise na gelatina para voar!", "Aqui os pulos são de astronauta!",
	"Pule no pudim para voar!", "Cuidado com o rio e o jacaré!", "Olha os fogos caindo do céu!", "Pó de fada: pulos bem altos!", "O salão encerado escorrega!", "Ligue a lanterna... tem alguém aí?", "Cuidado com a nevasca e o lago gelado!", "O que será que tem depois do portal?", "Barris rolando no convés!", "No fundo do mar o pulo é devagar!", "Cuidado com o tiranossauro!", "Cuidado com as pedras do templo!"]


static func world_of(phase: int) -> int:
	return clampi(phase / PER_WORLD, 0, COUNT - 1)


## Cenario da fase: os 3 primeiros mundos repetem os cenarios 0 a 4; o 4o usa 5 a 9.
static func biome_of(phase: int) -> int:
	if SPECIAL.has(phase):
		return SPECIAL[phase]
	return phase % PER_WORLD + (PER_WORLD if world_of(phase) == COUNT - 1 else 0)


## Duracao da fase em segundos: cada mundo tem fases mais longas. Os menores correm um pouco menos.
## Nas fases de chefao, e o tempo ate ele aparecer.
static func length(phase: int, ease: float) -> float:
	var s := 24.0 if is_boss(phase) else float([45.0, 55.0, 65.0, 70.0, 60.0][world_of(phase)])
	if phase >= EXPEDITION:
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
	return 4 + phase - EXPEDITION if phase >= EXPEDITION else phase / PER_WORLD


## Macas para ganhar a estrela da maca. Criancas com ritmo mais lento (ease < 1) precisam de menos.
static func apple_goal(phase: int, ease: float) -> int:
	var g := (25 if is_boss(phase) else 40) + 5 * world_of(phase)
	return int(float(g) * 0.6) if ease < 0.8 else g
