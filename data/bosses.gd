extends RefCounted
## Chefoes: um por ciclo de 5 fases (rodam em ordem: robo, dragao, golem, robo...).
## Se existirem as imagens em chefes/<id>_<quadro>.png elas sao usadas; senao vale o desenho por codigo
## (Art.boss) com o indice de cenario em FALLBACK.
## Quadros: idle0 idle1 idle2 windup throw hurt  (ver ARTES.md, parte 4)

const IDS := ["robo", "dragao", "golem"]
const NAMES := ["Rei Robô Maluco", "Dragão Tempestade", "Golem de Cristal"]
const FALLBACK := [4, 1, 0]
const FRAMES := ["idle0", "idle1", "idle2", "windup", "throw", "hurt"]
const FLOATING := [false, false, false]
## projétil de cada chefão (chefes/proj_<nome>.png); sem imagem, usa o pedregulho desenhado por código
const PROJECTILES := ["energy", "fire", "rock"]
const HP := 3            # no primeiro mundo; cada mundo seguinte tem 1 a mais (ate 5)
const MAX_HP := 5
## desafio que machuca cada chefao (game/challenge.gd); o Golem mistura os tres no ultimo golpe
const CHALLENGE := ["ball", "buckets", "arrows"]
const REWARD_SCORE := 300
const REWARD_APPLES := 40


static func idx(cycle: int) -> int:
	return cycle % IDS.size()


static func name_of(cycle: int) -> String:
	return NAMES[idx(cycle)]


static func projectile(cycle: int) -> String:
	return PROJECTILES[idx(cycle)]


static func hp_for(cycle: int) -> int:
	return mini(HP + cycle, MAX_HP)


static func challenge(cycle: int) -> String:
	return CHALLENGE[idx(cycle)]
