extends RefCounted
## Aventura: 4 mundos de 5 fases (uma por cenario; o 4o tem cenarios proprios). A 5a fase de cada mundo tem o chefao.
## Vencer o chefao do ultimo mundo termina o jogo (tela de festa) e libera a corrida infinita.

const Biomes = preload("res://data/biomes.gd")
const MANSION_PHASE := 11   # fase 12: no mundo da noite, no lugar do Deserto repetido
const COUNT := 4
const PER_WORLD := 5
const TOTAL := COUNT * PER_WORLD
const NAMES := ["Mundo do Robô", "Mundo do Dragão", "Mundo do Golem", "Mundo da Magia"]
## hora do dia em que cada fase comeca (World.cycle): manha, por do sol e noite
const CYCLE := [0.10, 0.42, 0.56, 0.10]
## novidade de cada cenario (texto do aviso)
const NEWS := ["Cuidado com os buracos!", "Lá vem a tempestade de areia!", "O gelo faz escorregar!", "Pise na gelatina para voar!", "Aqui os pulos são de astronauta!",
	"Pule no pudim para voar!", "Cuidado com o rio e o jacaré!", "Olha os fogos caindo do céu!", "Pó de fada: pulos bem altos!", "O salão encerado escorrega!", "Ligue a lanterna... tem alguém aí?"]


static func world_of(phase: int) -> int:
	return clampi(phase / PER_WORLD, 0, COUNT - 1)


## Cenario da fase: os 3 primeiros mundos repetem os cenarios 0 a 4; o 4o usa 5 a 9.
static func biome_of(phase: int) -> int:
	if phase == MANSION_PHASE and Biomes.mansion_ready():
		return Biomes.MANSION
	return phase % PER_WORLD + (PER_WORLD if world_of(phase) == COUNT - 1 else 0)


static func is_boss(phase: int) -> bool:
	return phase % PER_WORLD == PER_WORLD - 1


## Macas para ganhar a estrela da maca. Criancas com ritmo mais lento (ease < 1) precisam de menos.
static func apple_goal(phase: int, ease: float) -> int:
	var g := 25 + 5 * world_of(phase)
	return int(float(g) * 0.6) if ease < 0.8 else g
