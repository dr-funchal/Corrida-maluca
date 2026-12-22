extends RefCounted
## Aventura: 3 mundos de 5 fases (uma por cenario). A 5a fase de cada mundo tem o chefao.
## Vencer o chefao do ultimo mundo termina o jogo (tela de festa) e libera a corrida infinita.

const COUNT := 3
const PER_WORLD := 5
const TOTAL := COUNT * PER_WORLD
const NAMES := ["Mundo do Robô", "Mundo do Dragão", "Mundo do Golem"]
## hora do dia em que cada fase comeca (World.cycle): manha, por do sol e noite
const CYCLE := [0.10, 0.42, 0.56]
## novidade de cada cenario (texto do aviso)
const NEWS := ["Cuidado com os buracos!", "Lá vem a tempestade de areia!", "O gelo faz escorregar!", "Pise na gelatina para voar!", "Aqui os pulos são de astronauta!"]


static func world_of(phase: int) -> int:
	return clampi(phase / PER_WORLD, 0, COUNT - 1)


static func is_boss(phase: int) -> bool:
	return phase % PER_WORLD == PER_WORLD - 1


## Macas para ganhar a estrela da maca. Criancas com ritmo mais lento (ease < 1) precisam de menos.
static func apple_goal(phase: int, ease: float) -> int:
	var g := 25 + 5 * world_of(phase)
	return int(float(g) * 0.6) if ease < 0.8 else g
