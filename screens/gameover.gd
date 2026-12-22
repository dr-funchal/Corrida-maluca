extends Node2D
## Tela de fim da corrida.

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const Biomes = preload("res://data/biomes.gd")

var _title: Label
var _score: Label
var _rec: Label
var _today: Label
var _photos: Array = []
var _hint_a: Label
var _hint_b: Label


func setup() -> void:
	add_child(UiKit.panel(Vector2(330, 130), Vector2(620, 460), Color(0.12, 0.08, 0.35, 0.82), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("Que corrida!", 66, Color(1, 0.85, 0.3), Vector2(330, 146), Vector2(620, 90))
	add_child(_title)
	_score = UiKit.label("0 pontos", 84, Color.WHITE, Vector2(330, 236), Vector2(620, 110))
	add_child(_score)
	_rec = UiKit.label("", 44, Color(1, 0.95, 0.5), Vector2(330, 340), Vector2(620, 64))
	add_child(_rec)
	_today = UiKit.label("", 28, Color(0.85, 0.9, 1), Vector2(330, 412), Vector2(620, 44))
	add_child(_today)
	_hint_a = UiKit.label("Botão A: jogar de novo", 38, Color.WHITE, Vector2(330, 468), Vector2(620, 50))
	add_child(_hint_a)
	_hint_b = UiKit.label("Botão B ou seta para baixo: trocar", 32, Color(0.85, 0.9, 1), Vector2(330, 520), Vector2(620, 50))
	add_child(_hint_b)
	for i in Players.count():
		var op := Avatars.photo(i, 88.0)
		if op != null:
			op.position = Vector2(348, 142)
			op.visible = false
			add_child(op)
		_photos.append(op)
	visible = false


func set_hints(a: String, b: String) -> void:
	_hint_a.text = a
	_hint_b.text = b


func show_result(player: int, score: int, new_record: bool, prev_best: int, phase: int) -> void:
	_title.text = "Que corrida!" if phase <= 1 else "Fase %d: %s" % [phase, Biomes.name_of((phase - 1) % Biomes.count())]
	_score.text = "%d pontos" % score
	_rec.text = "Novo recorde!" if new_record else "Faltaram %d para o recorde" % (prev_best - score + 1)
	# quem esta na frente hoje
	var top := 0
	for i in Players.count():
		if Save.best_today(i) > Save.best_today(top):
			top = i
	_today.text = "Hoje na frente: %s (%d)" % [Players.name_of(top), Save.best_today(top)] if Save.best_today(top) > 0 else ""
	for i in _photos.size():
		if _photos[i] != null:
			_photos[i].visible = (i == player)
	visible = true
