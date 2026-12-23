extends RefCounted
## Modos de jogo que quebram a corrida no meio da fase: "voo" (foguete), "fuga" (gigante atras) e
## "descida" (ladeira vista de tras, na fase do mesmo tema; bater custa maca e vida).

const MID := {0: "voo", 1: "descida", 2: "voo", 3: "fuga", 5: "voo", 6: "fuga", 7: "fuga", 8: "voo", 9: "descida",
	10: "voo", 11: "fuga", 12: "descida", 13: "fuga", 15: "fuga", 16: "descida", 17: "descida", 18: "descida"}
## segundo modo, mais adiante na fase: o golem persegue depois do voo na fase 11 e o
## Restaurante tem a descida depois da fuga
const LATE := {10: "fuga", 15: "descida"}
const LATE_AT := 0.8
const AT := 0.5          # ponto da fase em que o modo comeca (o relogio da fase para enquanto ele dura)
const AT_CITY := 0.6     # na Cidade, so depois do portal

## fase (a partir de 0) -> tema da descida (tabela em game/descida.gd)
const DESCENT := {1: "deserto", 9: "espaco", 12: "neve", 15: "restaurante", 16: "rio", 17: "china", 18: "ceu"}


static func length(kind: String, ease: float) -> float:
	var s: float = {"voo": 18.0, "fuga": 18.0, "descida": 32.0}[kind]
	return s * 0.75 if ease < 0.8 else s
