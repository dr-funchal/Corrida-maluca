extends Node2D
## Tela de fim da corrida.

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const X := 200.0               # quadro: canto esquerdo e largura
const WID := 880.0
const PAD := 36.0              # respiro entre o texto e a borda
const PHOTO := 104.0

const Players = preload("res://data/players.gd")

var _title: Label
var _score: Label
var _rec: Label
var _today: Label
var _photos: Array = []
var _hint_a: Label
var _hint_b: Label


func setup() -> void:
	add_child(UiKit.panel(Vector2(X, 130), Vector2(WID, 460), Color(0.12, 0.08, 0.35, 0.94), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("Que corrida!", 66, Color(1, 0.85, 0.3), Vector2(X + PAD + PHOTO + 16.0, 150), Vector2(WID - PAD * 2.0 - PHOTO - 16.0, 90))
	add_child(_title)
	_score = UiKit.label("0 pontos", 84, Color.WHITE, Vector2(X + PAD, 236), Vector2(WID - PAD * 2.0, 110))
	add_child(_score)
	_rec = UiKit.label("", 44, Color(1, 0.95, 0.5), Vector2(X + PAD, 340), Vector2(WID - PAD * 2.0, 64))
	add_child(_rec)
	_today = UiKit.label("", 28, Color(0.85, 0.9, 1), Vector2(X + PAD, 412), Vector2(WID - PAD * 2.0, 44))
	add_child(_today)
	_hint_a = UiKit.label("Botão A: jogar de novo", 38, Color.WHITE, Vector2(X + PAD, 468), Vector2(WID - PAD * 2.0, 50))
	add_child(_hint_a)
	_hint_b = UiKit.label("Botão B ou seta para baixo: trocar", 32, Color(0.85, 0.9, 1), Vector2(X + PAD, 520), Vector2(WID - PAD * 2.0, 50))
	add_child(_hint_b)
	for i in Players.count():
		var op := Avatars.photo(i, PHOTO)
		if op != null:
			op.position = Vector2(X + PAD - 8.0, 148)
			op.visible = false
			add_child(op)
		_photos.append(op)
	visible = false


func set_hints(a: String, b: String) -> void:
	UiKit.fit(_hint_a, a, 38, WID - PAD * 2.0)
	UiKit.fit(_hint_b, b, 32, WID - PAD * 2.0)


func show_result(player: int, score: int, new_record: bool, prev_best: int, phase: int, place: String) -> void:
	UiKit.fit(_title, "Que corrida!" if phase <= 1 else "Fase %d: %s" % [phase, place], 66, WID - PAD * 2.0 - PHOTO - 16.0)
	UiKit.fit(_score, "%d pontos" % score, 84, WID - PAD * 2.0)
	UiKit.fit(_rec, "Novo recorde!" if new_record else "Faltaram %d para o recorde" % (prev_best - score + 1), 44, WID - PAD * 2.0)
	# quem esta na frente hoje
	var top := 0
	for i in Players.count():
		if Save.best_today(i) > Save.best_today(top):
			top = i
	UiKit.fit(_today, "Hoje na frente: %s (%d)" % [Players.name_of(top), Save.best_today(top)] if Save.best_today(top) > 0 else "", 28, WID - PAD * 2.0)
	for i in _photos.size():
		if _photos[i] != null:
			_photos[i].visible = (i == player)
	visible = true
