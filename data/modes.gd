extends RefCounted
## Modos de jogo que quebram a corrida no meio da fase: "voo" (foguete), "fuga" (gigante atras) e
## "descida" (ladeira vista de tras, na fase do mesmo tema; bater custa maca e vida).

const MID := {0: "voo", 1: "descida", 2: "voo", 3: "fuga", 4: "descida", 5: "fuga", 6: "descida", 7: "voo", 8: "descida",
	9: "descida", 10: "descida", 11: "fuga", 12: "canhao", 13: "canhao", 14: "ladrao", 15: "fuga", 16: "fuga",
	17: "descida", 18: "fuga", 19: "descida", 20: "voo", 21: "fuga"}
## segundo modo, mais adiante na fase
const LATE := {1: "ladrao", 2: "ladrao", 5: "descida", 6: "ladrao", 11: "ladrao", 12: "descida", 13: "descida", 14: "descida",
	17: "ladrao", 18: "descida", 19: "ladrao", 20: "descida", 21: "descida"}
const LATE_AT := 0.8
const AT := 0.5          # ponto da fase em que o modo comeca (o relogio da fase para enquanto ele dura)
const AT_CITY := 0.6     # na Cidade, so depois do portal

## fase (a partir de 0) -> tema da descida (tabela em game/descida.gd)
const DESCENT := {1: "deserto", 4: "espaco", 5: "restaurante", 6: "china", 8: "ceu", 9: "neve", 10: "rio",
	12: "mina", 13: "pirata", 14: "mar",
	17: "metro", 18: "patinete", 19: "rolima", 20: "sena", 21: "lambreta"}
## quem leva as macas em cada cenario (game/ladrao.gd)
const THIEF := {1: "raposa", 2: "pinguim", 7: "pandav", 13: "papagaio", 14: "peixe", 15: "filhote", 16: "macaco",
	17: "guaxinim", 19: "guaxinim"}


static func length(kind: String, ease: float) -> float:
	var s: float = {"voo": 18.0, "fuga": 18.0, "descida": 32.0, "ladrao": 24.0, "canhao": 22.0}[kind]
	return s * 0.75 if ease < 0.8 else s
