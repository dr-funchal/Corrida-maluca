extends Node2D
## Tela de escolha do jogador. Mostra um cartao por jogador cadastrado em data/players.gd.

signal start_requested(player: int)
signal board_requested
signal extras_requested

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0

var sel := 0

var _title: Label
var _cards: Array = []
var _sbs: Array = []
var _heroes: Array = []
var _photos: Array = []
var _recs: Array = []
var _apples: Array = []
var _levels: Array = []
var _cx: Array = []
var _cw := 420.0


func setup() -> void:
	var n := Players.count()
	_cw = minf(420.0, (1220.0 - float(n - 1) * 20.0) / float(n))
	var compact := n > 2
	_title = UiKit.label("Corrida Maluca", 112, Color(1.0, 0.78, 0.2), Vector2(0, 26), Vector2(W, 140))
	add_child(_title)
	add_child(UiKit.label("Quem vai correr agora?", 46, Color.WHITE, Vector2(0, 170), Vector2(W, 60)))
	var pd := 150.0 if compact else 176.0
	for i in n:
		var cx := 640.0 + (float(i) - float(n - 1) * 0.5) * (_cw + 20.0)
		_cx.append(cx)
		var card := UiKit.panel(Vector2(cx - _cw / 2.0, 250.0), Vector2(_cw, 380.0), Color(1, 1, 1, 0.25), Color(1, 1, 1, 0.5), 6, 40)
		add_child(card)
		_cards.append(card)
		_sbs.append(card.get_theme_stylebox("panel"))
		add_child(UiKit.label(Players.name_of(i), 42 if compact else 56, Color.WHITE, Vector2(cx - _cw / 2.0, 262.0), Vector2(_cw, 70)))
	for i in n:
		var cx: float = _cx[i]
		var pc := Avatars.photo(i, pd)
		if pc != null:
			pc.position = Vector2(cx - pd / 2.0, 330.0)
			add_child(pc)
		_photos.append(pc)
		var ph := Avatars.build_hero(i, self)
		_heroes.append(ph)
		var rl := UiKit.label("Recorde: 0", 28 if compact else 34, Color(1, 0.95, 0.6), Vector2(cx - _cw / 2.0, 556.0), Vector2(_cw, 46))
		add_child(rl)
		_recs.append(rl)
		var al := UiKit.label("Maçãs: 0", 26 if compact else 30, Color(1, 0.72, 0.72), Vector2(cx - _cw / 2.0, 592.0), Vector2(_cw, 40))
		add_child(al)
		_apples.append(al)
		var badge := UiKit.icon("nivel0", Vector2(cx - _cw / 2.0 + 44.0, 366.0), 64)
		add_child(badge)
		_levels.append(badge)
	add_child(UiKit.hints([["dpad", "Escolher"], ["ok", "Jogar"], ["menu", "Mais opções"], ["back", "Sair"]], 658))
	visible = false


func open() -> void:
	visible = true
	for i in Players.count():
		_recs[i].text = "Recorde: %d" % Save.best(i)
		_apples[i].text = "Maçãs: %d" % Save.apples(i)
		_levels[i].texture = load("res://icones/nivel%d.png" % Save.level(i))
		Avatars.apply_costumes(_heroes[i], i)


func close() -> void:
	visible = false


## Chamado a cada quadro enquanto o menu esta aberto.
func update(delta: float, t: float) -> void:
	var n := Players.count()
	var compact := n > 2
	_title.position.y = 26.0 + sin(t * 2.2) * 7.0
	if Input.is_action_just_pressed("left") and sel > 0:
		sel -= 1
		Sound.play("blip")
	if Input.is_action_just_pressed("right") and sel < n - 1:
		sel += 1
		Sound.play("blip")
	for i in n:
		var on := (i == sel)
		var target := 1.06 if on else 0.92
		var s := lerpf(float(_cards[i].scale.x), target, minf(1.0, 12.0 * delta))
		_cards[i].scale = Vector2(s, s)
		var sb: StyleBoxFlat = _sbs[i]
		sb.bg_color = Color(1, 0.95, 0.5, 0.42) if on else Color(1, 1, 1, 0.16)
		sb.border_color = Color(1, 0.85, 0.2) if on else Color(1, 1, 1, 0.4)
		var has: bool = _photos[i] != null
		var hs := Players.hero_scale(i) * (0.62 if compact else 0.8) * s if has else Players.hero_scale(i) * (1.3 if compact else 1.55) * s
		var rt: Node2D = _heroes[i]["root"]
		rt.scale = Vector2(hs, hs)
		if has:
			_photos[i].scale = Vector2(s, s)
		var bounce := absf(sin(t * 6.0)) if on else 0.0
		Avatars.set_pose(_heroes[i], Avatars.menu_pose(i, "jump" if bounce > 0.45 else "stand"), i)
		var cx: float = _cx[i]
		var base_x := cx + (_cw * 0.33 if has else -10.0)
		var base_y := 560.0 if not has else 548.0
		rt.position = Vector2(base_x, base_y - bounce * 22.0)
	if Input.is_action_just_pressed("jump"):
		start_requested.emit(sel)
	elif Input.is_action_just_pressed("duck"):
		board_requested.emit()
	elif Input.is_action_just_pressed("menu"):
		extras_requested.emit()
