extends RefCounted
## Parametros de UMA corrida. Dificuldade por crianca, modo pratica, revezamento,
## desafio do dia, montaria e companheiro passam a ser so valores diferentes aqui.

var player := 0
var speed_mult := 1.0
var lives := 3
var ease := 1.0           # ritmo dos desafios novos
var level := 1.0          # desafio de cada pessoa ("level" em data/players.gd): maior = mais dificil
var hit_scale := 1.0      # tamanho da colisao do heroi
var invul := 1.7          # protecao depois de bater (s)
var collisions := true    # false = modo pratica
var seed := 0             # != 0 = corrida repetivel (desafio do dia)
var mount := ""
var pet := ""


static func for_player(i: int) -> RefCounted:
	var N = load("res://data/niveis.gd")
	var lv: int = Save.level(i)
	var c = load("res://core/run_config.gd").new()
	c.player = i
	c.speed_mult = N.SPEED[lv]
	c.lives = N.LIVES[lv]
	c.ease = N.EASE[lv]
	c.level = N.CHALLENGE[lv]
	c.hit_scale = N.HIT[lv]
	c.invul = N.INVUL[lv]
	return c
