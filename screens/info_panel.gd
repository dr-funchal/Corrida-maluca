extends Node2D
## Resultado do revezamento: trofeu com a soma da equipe e uma coluna por corredor, com foto. Fecha com qualquer botao.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const GOLD := Color(1, 0.85, 0.3)
const BASE := 596.0

var _dyn: Node2D
var _bars: Array = []       # [painel, altura final, foto, numero]
var _trophy: Sprite2D
var _age := 0.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(60, 24), Vector2(1160, 672), Color(0.13, 0.08, 0.38, 0.95), GOLD, 8, 44))
	_dyn = Node2D.new()
	add_child(_dyn)
	add_child(UiKit.hints([["ok", "Continuar"]], 640))
	visible = false


## team: [{player, score}]
func open_team(team: Array, total: int, best: int, record: bool) -> void:
	visible = true
	_age = 0.0
	_bars.clear()
	for ch in _dyn.get_children():
		ch.queue_free()
	_trophy = UiKit.icon("trophy", Vector2(260, 270), 300)
	_dyn.add_child(_trophy)
	_dyn.add_child(UiKit.label("Equipe", 40, Color.WHITE, Vector2(90, 420), Vector2(340, 56)))
	_dyn.add_child(UiKit.label(str(total), 84, GOLD, Vector2(90, 462), Vector2(340, 112)))
	_dyn.add_child(UiKit.label("Novo recorde!" if record else "Recorde: %d" % best, 30, Color(0.55, 1.0, 0.65) if record else Color(0.85, 0.9, 1), Vector2(90, 574), Vector2(340, 44)))
	var top := 1
	for m in team:
		top = maxi(top, int(m["score"]))
	var cw := minf(190.0, 740.0 / float(team.size()))
	var x0 := 820.0 - cw * float(team.size()) / 2.0
	for k in team.size():
		var i: int = team[k]["player"]
		var cx := x0 + cw * (float(k) + 0.5)
		var col := Players.color_of(i)
		var bar := UiKit.panel(Vector2(cx - cw * 0.4, BASE), Vector2(cw * 0.8, 40), col, Color.WHITE, 4, 22)
		_dyn.add_child(bar)
		var num := UiKit.label(str(team[k]["score"]), 36, Color.WHITE, Vector2(cx - cw / 2.0, 0), Vector2(cw, 50))
		_dyn.add_child(num)
		var ph := Avatars.photo(i, minf(130.0, cw - 14.0))
		if ph == null:
			ph = UiKit.label(Players.name_of(i), 30, Color.WHITE, Vector2.ZERO, Vector2(cw, 44))
		ph.position.x = cx - ph.size.x / 2.0
		_dyn.add_child(ph)
		_bars.append([bar, 80.0 + 270.0 * float(team[k]["score"]) / float(top), ph, num])
	_grow(0.0)


func _grow(u: float) -> void:
	for b in _bars:
		var h: float = maxf(60.0, float(b[1]) * u)
		b[0].position.y = BASE - h
		b[0].size.y = h
		b[2].position.y = BASE - h - b[2].size.y - 6.0
		b[3].position.y = BASE - 56.0


func close() -> void:
	visible = false


func update(delta: float) -> bool:
	_age += delta
	_grow(1.0 - pow(1.0 - clampf(_age / 1.2, 0.0, 1.0), 3.0))
	_trophy.rotation = sin(_age * 3.0) * 0.06
	if _age > 0.6 and (Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("duck")):
		Sound.play("blip")
		closed.emit()
		return true
	return false
