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

## como cada peca veste: [tamanho, dx, dy, dx a mais quando esta de lado] a partir do encaixe (topo da cabeca, olhos ou costas)
const WEAR := {
	"party": [84.0, 0.0, -25.0], "crown": [78.0, 0.0, -18.0], "wizard": [104.0, 0.0, -31.0],
	"cap": [118.0, 4.0, -7.0], "pirate": [120.0, 0.0, -15.0], "chef": [120.0, 0.0, -26.0], "unicorn": [105.0, 0.0, -10.0],
	"catears": [105.0, 0.0, -10.0], "cowboy": [134.0, 0.0, -17.0], "viking": [128.0, 0.0, -12.0], "bow": [62.0, -16.0, 2.0],
	"glasses": [66.0, 0.0, 0.0], "heartglasses": [70.0, 0.0, 0.0], "starglasses": [74.0, 0.0, 0.0],
	"clownnose": [28.0, 0.0, 14.0, 13.0], "mustache": [44.0, 0.0, 22.0, 3.0],
	"cape": [130.0, -12.0, 32.0], "angel": [190.0, -8.0, -4.0], "butterfly": [170.0, -8.0, 0.0],
	"jetpack": [160.0, -16.0, 6.0], "backpack": [150.0, -18.0, 8.0], "shell": [158.0, -14.0, 18.0],
}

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
