extends RefCounted
## Loja do guarda-roupa. slot: head (cabeca), face (rosto), back (costas), pet (companheiro), mount (montaria).
## A figura de cada item e icones/<id>.png (3D, tools/cenarios3d/icones.js); a mesma figura veste o heroi (WEAR)
## ou corre com ele (PETS). A montaria usa montaria/<jogador>_m*.png. A fala e voz/loja_<id>.wav.

const SLOTS := ["head", "face", "back", "pet", "mount"]
const SLOT_NAMES := {"head": "Cabeça", "face": "Rosto", "back": "Costas", "pet": "Companheiro", "mount": "Montaria"}

const LIST := [
	{"id": "party", "slot": "head", "name": "Chapéu de festa", "price": 40},
	{"id": "cap", "slot": "head", "name": "Boné", "price": 50},
	{"id": "crown", "slot": "head", "name": "Coroa", "price": 60},
	{"id": "bow", "slot": "head", "name": "Laço", "price": 60},
	{"id": "chef", "slot": "head", "name": "Chapéu de cozinheiro", "price": 70},
	{"id": "wizard", "slot": "head", "name": "Chapéu de mago", "price": 80},
	{"id": "catears", "slot": "head", "name": "Orelhas de gato", "price": 90},
	{"id": "cowboy", "slot": "head", "name": "Chapéu de vaqueiro", "price": 100},
	{"id": "pirate", "slot": "head", "name": "Chapéu de pirata", "price": 120},
	{"id": "unicorn", "slot": "head", "name": "Chifre de unicórnio", "price": 140},
	{"id": "viking", "slot": "head", "name": "Capacete viking", "price": 160},
	{"id": "clownnose", "slot": "face", "name": "Nariz de palhaço", "price": 30},
	{"id": "mustache", "slot": "face", "name": "Bigode", "price": 40},
	{"id": "glasses", "slot": "face", "name": "Óculos escuros", "price": 50},
	{"id": "heartglasses", "slot": "face", "name": "Óculos de coração", "price": 70},
	{"id": "starglasses", "slot": "face", "name": "Óculos de estrela", "price": 70},
	{"id": "backpack", "slot": "back", "name": "Mochila sapinho", "price": 80},
	{"id": "cape", "slot": "back", "name": "Capa", "price": 100},
	{"id": "shell", "slot": "back", "name": "Casco de tartaruga", "price": 120},
	{"id": "butterfly", "slot": "back", "name": "Asas de borboleta", "price": 150},
	{"id": "angel", "slot": "back", "name": "Asas de anjo", "price": 180},
	{"id": "jetpack", "slot": "back", "name": "Mochila foguete", "price": 200},
	{"id": "toto", "slot": "pet", "name": "Totó, o cachorrinho", "price": 150},
	{"id": "kitten", "slot": "pet", "name": "Gatinho", "price": 170},
	{"id": "bunny", "slot": "pet", "name": "Coelhinho", "price": 190},
	{"id": "dino", "slot": "pet", "name": "Dinossauro", "price": 220},
	{"id": "orion", "slot": "mount", "name": "Orion, o leopardo", "price": 250},
]

## Como cada peca veste, a partir dos pontos de data/encaixes.gd:
## [ponto da figura que encosta no heroi (px), largura de referencia da figura (px), tamanho, deslocamento].
## Tamanho e deslocamento sao medidos na largura da cabeca (cabeca e rosto) ou do corpo (costas).
const WEAR := {
	"party": [Vector2(127, 215), 150.0, 0.80, Vector2(0, 0.12)],
	"cap": [Vector2(112, 190), 145.0, 1.10, Vector2(0, 0.42)],
	"explorador": [Vector2(77, 74), 110.0, 1.02, Vector2(0, 0.30)],   # so no Templo (nao vai a loja)
	"chicote": [Vector2(48, 30), 96.0, 0.62, Vector2(0, 0)],
	"crown": [Vector2(127, 208), 175.0, 0.94, Vector2(0, 0.24)],
	"bow": [Vector2(127, 150), 220.0, 0.66, Vector2(-0.26, 0.14)],
	"chef": [Vector2(127, 208), 130.0, 0.98, Vector2(0, 0.26)],
	"wizard": [Vector2(127, 204), 135.0, 0.98, Vector2(0, 0.26)],
	"catears": [Vector2(127, 152), 185.0, 1.06, Vector2(0, 0.0)],
	"cowboy": [Vector2(128, 190), 110.0, 0.92, Vector2(0, 0.26)],
	"pirate": [Vector2(128, 192), 220.0, 1.60, Vector2(0, 0.28)],
	"unicorn": [Vector2(127, 158), 182.0, 1.06, Vector2(0, 0.0)],
	"viking": [Vector2(128, 200), 155.0, 1.12, Vector2(0, 0.38)],
	"glasses": [Vector2(127, 130), 218.0, 0.90, Vector2(0, 0)],
	"heartglasses": [Vector2(127, 130), 218.0, 0.94, Vector2(0, 0)],
	"starglasses": [Vector2(127, 130), 218.0, 1.00, Vector2(0, 0)],
	"clownnose": [Vector2(127, 130), 143.0, 0.26, Vector2(0, 0.22)],
	"mustache": [Vector2(127, 132), 218.0, 0.52, Vector2(0, 0.35)],
	"cape": [Vector2(127, 62), 200.0, 2.50, Vector2(0, -0.08)],
	"angel": [Vector2(127, 135), 190.0, 3.20, Vector2(0, 0.10)],
	"butterfly": [Vector2(124, 125), 212.0, 3.10, Vector2(0, 0.15)],
	"jetpack": [Vector2(127, 100), 150.0, 1.60, Vector2(0, 0.10)],
	"backpack": [Vector2(127, 100), 140.0, 1.60, Vector2(0, 0.10)],
	"shell": [Vector2(127, 110), 205.0, 2.30, Vector2(0, 0.20)],
}
## de lado: figura propria (cenarios/v_<id>.png) para o que muda de forma
const SIDE := {
	"explorador": [Vector2(76, 74), 110.0, 1.02, Vector2(0.02, 0.30)],
	"glasses": [Vector2(110, 81), 100.0, 0.52, Vector2(-0.05, 0)],
	"heartglasses": [Vector2(110, 81), 100.0, 0.54, Vector2(-0.05, 0)],
	"starglasses": [Vector2(110, 81), 100.0, 0.58, Vector2(-0.05, 0)],
	"mustache": [Vector2(100, 66), 100.0, 0.36, Vector2(0.07, 0.32)],
	"cape": [Vector2(272, 42), 250.0, 2.50, Vector2(0.28, -0.14)],
	"angel": [Vector2(262, 238), 200.0, 2.35, Vector2(0.10, 0.22)],
	"butterfly": [Vector2(262, 228), 215.0, 2.30, Vector2(0.10, 0.22)],
	"jetpack": [Vector2(165, 110), 125.0, 1.00, Vector2(-0.02, 0.30)],
	"backpack": [Vector2(160, 100), 125.0, 1.10, Vector2(0.02, 0.28)],
	"shell": [Vector2(185, 130), 165.0, 1.30, Vector2(0.08, 0.42)],
}
const NOSE_SIDE := Vector2(0.13, 0.18)
const NOSE_TURN := Vector2(0.05, 0.21)
const WINGS := ["angel", "butterfly"]
const PACKS := ["backpack", "jetpack", "shell"]   # de lado passam na frente do cabelo comprido, senao sumiriam

## companheiro -> figura de lado em icones/
const PETS := {"toto": "pet_toto", "kitten": "kitten", "bunny": "bunny", "dino": "dino"}


## Companheiro em uso (ou "" se nenhum).
static func pet_of(i: int) -> String:
	var id: String = Save.equipped(i, "pet")
	return id if PETS.has(id) and Save.owns(i, id) else ""


static func item(id: String) -> Dictionary:
	for it in LIST:
		if it["id"] == id:
			return it
	return {}
