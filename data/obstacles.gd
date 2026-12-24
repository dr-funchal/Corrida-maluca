extends RefCounted
## Obstaculos de chao: id -> [meia-largura, altura] da area de colisao.
## O desenho de cada id fica em Art.obstacle(). Cada bioma escolhe os seus em data/biomes.gd.

const DEF := {
	"caixote": [42.0, 84.0], "parede_gelo": [44.0, 232.0], "parede_biscoito": [40.0, 232.0],
	"fardo": [34.0, 72.0], "vaso": [28.0, 82.0], "caveira": [34.0, 72.0], "presentes": [36.0, 84.0], "treno_neve": [48.0, 62.0], "gelatina": [38.0, 66.0], "rosquinha": [36.0, 70.0], "robo": [30.0, 84.0],
	"rock": [40.0, 62.0], "rock_sand": [40.0, 62.0], "rock_ice": [40.0, 62.0], "rock_moon": [40.0, 62.0],
	"cactus": [30.0, 100.0], "log": [62.0, 52.0], "mushroom": [38.0, 70.0],
	"snowman": [34.0, 104.0], "lollipop": [28.0, 114.0], "cupcake": [40.0, 74.0],
	"alien": [36.0, 80.0], "crystal": [32.0, 96.0],
	"meteor": [34.0, 60.0], "boulder": [34.0, 68.0],
	"hole": [60.0, 14.0], "ice": [240.0, 14.0], "jelly": [46.0, 44.0],
	"burger": [40.0, 70.0], "soda": [28.0, 96.0], "pizza": [36.0, 84.0], "pudding": [46.0, 44.0],
	"croc": [60.0, 52.0], "jaguar": [48.0, 88.0], "anaconda": [42.0, 98.0], "frog": [38.0, 58.0], "river": [60.0, 14.0],
	"panda": [36.0, 86.0], "bao": [40.0, 92.0], "lion": [50.0, 90.0], "lantern": [30.0, 96.0], "firework": [34.0, 60.0],
	"hat": [36.0, 104.0], "pumpkin": [42.0, 68.0], "teacup": [40.0, 66.0], "lamp": [40.0, 62.0],
	"clock": [30.0, 98.0], "candle": [32.0, 98.0], "teapot": [40.0, 70.0], "rose": [36.0, 100.0], "wax": [240.0, 14.0],
	"bau": [44.0, 72.0], "mao": [32.0, 98.0], "caixa": [36.0, 92.0],
	"ourico": [42.0, 74.0], "treno": [46.0, 72.0], "pinguins": [28.0, 100.0], "lago": [240.0, 14.0],
	"fliperama": [36.0, 90.0], "triciclo": [46.0, 72.0], "poste": [30.0, 98.0],
	"barril": [34.0, 74.0], "bautesouro": [46.0, 76.0], "ancora": [34.0, 96.0], "balas": [46.0, 68.0], "carangueijo": [42.0, 60.0],
	"ostra": [50.0, 68.0], "coral": [34.0, 92.0], "ourico_mar": [44.0, 68.0], "eremita": [46.0, 68.0],
	"tronco": [62.0, 56.0], "ovo": [34.0, 92.0], "ninho": [48.0, 62.0], "pedralava": [44.0, 66.0], "planta": [32.0, 96.0],
	"pedrarolante": [38.0, 68.0], "coluna": [30.0, 92.0], "vaso_antigo": [34.0, 86.0], "cobra": [34.0, 78.0], "tocha": [22.0, 96.0],
	"banca": [36.0, 88.0], "pipoca": [36.0, 92.0], "hidrante": [26.0, 76.0], "cone": [28.0, 72.0], "motoboy": [34.0, 94.0], "onibus": [56.0, 100.0],
	"tambor": [40.0, 74.0], "acaraje": [40.0, 90.0], "coco": [32.0, 58.0], "mesinha": [46.0, 78.0], "baguetes": [34.0, 72.0], "tonel": [30.0, 74.0],
	"coluna_caida": [52.0, 62.0], "anfora": [30.0, 84.0], "pizza_carro": [46.0, 76.0],
	"proj_cone": [30.0, 60.0], "proj_coco": [30.0, 60.0], "proj_anfora": [30.0, 60.0],
	"proj_bala": [30.0, 60.0], "proj_tinta": [30.0, 60.0], "proj_lava": [30.0, 60.0], "proj_bloco": [30.0, 60.0],
	"proj_rose": [34.0, 68.0], "proj_rock": [34.0, 68.0], "proj_energy": [34.0, 68.0], "proj_fire": [34.0, 68.0],
}
