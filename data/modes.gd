extends RefCounted
## Modos de jogo que quebram a corrida: "voo" (foguete) e "fuga" (gigante atras) entram no meio da fase;
## a descida maluca acontece a caminho de um mundo novo, sem risco de perder vida.

const MID := {0: "voo", 1: "fuga", 2: "voo", 3: "fuga", 5: "voo", 6: "fuga", 7: "fuga", 8: "voo",
	10: "voo", 11: "fuga", 12: "voo", 13: "fuga", 15: "fuga", 16: "voo", 17: "voo", 18: "fuga"}
const AT := 0.5          # ponto da fase em que o modo comeca (o relogio da fase para enquanto ele dura)
const AT_CITY := 0.6     # na Cidade, so depois do portal

## fase em que se chega -> tema da descida (tabela em game/descida.gd)
const DESCENT := {5: "rio", 10: "neve", 15: "ceu"}


static func length(kind: String, ease: float) -> float:
	var s: float = {"voo": 18.0, "fuga": 18.0, "descida": 32.0}[kind]
	return s * 0.75 if ease < 0.8 else s
