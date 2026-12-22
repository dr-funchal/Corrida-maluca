extends RefCounted
## Obstaculos de chao: id -> [meia-largura, altura] da area de colisao.
## O desenho de cada id fica em Art.obstacle(). Cada bioma escolhe os seus em data/biomes.gd.

const DEF := {
	"rock": [40.0, 62.0], "rock_sand": [40.0, 62.0], "rock_ice": [40.0, 62.0], "rock_moon": [40.0, 62.0],
	"cactus": [30.0, 100.0], "log": [62.0, 52.0], "mushroom": [38.0, 70.0],
	"snowman": [34.0, 104.0], "lollipop": [28.0, 114.0], "cupcake": [40.0, 74.0],
	"alien": [36.0, 80.0], "crystal": [32.0, 96.0],
	"meteor": [34.0, 60.0], "boulder": [34.0, 68.0],
	"hole": [60.0, 14.0], "ice": [240.0, 14.0], "jelly": [46.0, 44.0],
	"proj_rock": [34.0, 68.0], "proj_energy": [34.0, 68.0], "proj_fire": [34.0, 68.0],
}
