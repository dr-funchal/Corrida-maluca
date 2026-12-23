extends RefCounted
## Modos de jogo que quebram a corrida no meio da fase: "voo" (foguete), "fuga" (gigante atras) e
## "descida" (ladeira vista de tras, na fase do mesmo tema; bater custa maca e vida).

const MID := {0: "voo", 1: "descida", 2: "voo", 3: "fuga", 5: "voo", 6: "fuga", 7: "fuga", 8: "voo", 9: "descida",
	10: "voo", 11: "fuga", 12: "descida", 13: "fuga", 15: "fuga", 16: "descida", 17: "descida", 18: "descida",
	20: "canhao", 21: "ladrao", 22: "fuga", 23: "canhao",
	24: "descida", 25: "fuga", 26: "descida", 27: "voo", 28: "fuga"}
## segundo modo, mais adiante na fase: o golem persegue depois do voo na fase 11 e o
## Restaurante tem a descida depois da fuga
const LATE := {1: "ladrao", 7: "ladrao", 10: "fuga", 15: "descida", 17: "ladrao",
	20: "descida", 21: "descida", 22: "ladrao", 23: "descida",
	24: "ladrao", 25: "descida", 26: "ladrao", 27: "descida", 28: "descida"}
const LATE_AT := 0.8
const AT := 0.5          # ponto da fase em que o modo comeca (o relogio da fase para enquanto ele dura)
const AT_CITY := 0.6     # na Cidade, so depois do portal

## fase (a partir de 0) -> tema da descida (tabela em game/descida.gd)
const DESCENT := {1: "deserto", 9: "espaco", 12: "neve", 15: "restaurante", 16: "rio", 17: "china", 18: "ceu",
	20: "pirata", 21: "mar", 23: "mina",
	24: "metro", 25: "patinete", 26: "rolima", 27: "sena", 28: "lambreta"}
## quem leva as macas em cada cenario (game/ladrao.gd)
const THIEF := {1: "raposa", 2: "pinguim", 7: "pandav", 13: "papagaio", 14: "peixe", 15: "filhote", 16: "macaco",
	17: "guaxinim", 19: "guaxinim"}


static func length(kind: String, ease: float) -> float:
	var s: float = {"voo": 18.0, "fuga": 18.0, "descida": 32.0, "ladrao": 24.0, "canhao": 22.0}[kind]
	return s * 0.75 if ease < 0.8 else s
