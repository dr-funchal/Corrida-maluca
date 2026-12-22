extends Node2D
## Painel de informacao simples: titulo, linhas de texto e uma dica. Fecha com qualquer botao.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")

const W := 1280.0

var _dyn: Node2D
var _age := 0.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(250, 60), Vector2(780, 600), Color(0.12, 0.08, 0.35, 0.94), Color(1, 0.85, 0.3), 8, 44))
	_dyn = Node2D.new()
	add_child(_dyn)
	visible = false


func open(title: String, lines: Array, hint: String = "Aperte qualquer botão para continuar") -> void:
	visible = true
	_age = 0.0
	for ch in _dyn.get_children():
		ch.queue_free()
	_dyn.add_child(UiKit.label(title, 56, Color(1, 0.85, 0.3), Vector2(250, 78), Vector2(780, 76)))
	for k in lines.size():
		var big := k == 0
		var y := 180.0 if big else 290.0 + float(k - 1) * 56.0
		_dyn.add_child(UiKit.label(str(lines[k]), 60 if big else 36, Color(1, 0.95, 0.5) if big else Color(0.9, 0.93, 1), Vector2(250, y), Vector2(780, 76 if big else 50)))
	_dyn.add_child(UiKit.label(hint, 28, Color(0.85, 0.9, 1), Vector2(250, 610), Vector2(780, 40)))


func close() -> void:
	visible = false


func update(delta: float) -> bool:
	_age += delta
	if _age > 0.6 and (Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("duck")):
		Sound.play("blip")
		closed.emit()
		return true
	return false
