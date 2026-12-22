extends RefCounted
## Loja do guarda-roupa. slot: head (cabeca), face (rosto), back (costas), pet (companheiro), mount (montaria).
## O desenho de cada item de fantasia fica em Art.costume(); pet em Art.pet_dog(); montaria usa montaria/<jogador>_m*.png.

const SLOTS := ["head", "face", "back", "pet", "mount"]
const SLOT_NAMES := {"head": "Cabeça", "face": "Rosto", "back": "Costas", "pet": "Companheiro", "mount": "Montaria"}

const LIST := [
	{"id": "party", "slot": "head", "name": "Chapéu de festa", "price": 40},
	{"id": "crown", "slot": "head", "name": "Coroa", "price": 60},
	{"id": "wizard", "slot": "head", "name": "Chapéu de mago", "price": 80},
	{"id": "glasses", "slot": "face", "name": "Óculos escuros", "price": 50},
	{"id": "cape", "slot": "back", "name": "Capa", "price": 100},
	{"id": "toto", "slot": "pet", "name": "Totó, o cachorrinho", "price": 150},
	{"id": "orion", "slot": "mount", "name": "Orion, o leopardo", "price": 250},
]


static func item(id: String) -> Dictionary:
	for it in LIST:
		if it["id"] == id:
			return it
	return {}
