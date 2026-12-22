extends Node2D
## Lista vertical generica (setas para cima/baixo escolhem, OK confirma, Voltar fecha).
## Serve de base para o menu de opcoes, o revezamento e o guarda-roupa.

signal chosen(id: String)
signal closed

const UiKit = preload("res://screens/ui_kit.gd")

const W := 1280.0
const ROWS := 10
const PITCH := 43.5

var sel := 0
var px := 190.0      # posicao x do painel
var pw := 900.0      # largura do painel
var font := 32
var items: Array = []     # [{id, text}]
var _title: Label
var _sub: Label
var _hint: Label
var _hl: Panel
var _labels: Array = []
var _msg: Label
var _msg_t := 0.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(px, 36), Vector2(pw, 648), Color(0.12, 0.08, 0.35, 0.92), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("", 52 if pw > 800 else 44, Color(1, 0.85, 0.3), Vector2(px, 48), Vector2(pw, 70))
	add_child(_title)
	_sub = UiKit.label("", 26, Color(0.85, 0.9, 1), Vector2(px, 118), Vector2(pw, 44))
	add_child(_sub)
	_hl = UiKit.panel(Vector2(px + 30.0, 176), Vector2(pw - 60.0, 44), Color(1, 0.85, 0.3, 0.28), Color(1, 0.85, 0.3), 4, 22)
	add_child(_hl)
	for k in ROWS:
		var l := UiKit.label("", font, Color.WHITE, Vector2(px + 50.0, 178.0 + float(k) * PITCH), Vector2(pw - 80.0, 48), HORIZONTAL_ALIGNMENT_LEFT)
		add_child(l)
		_labels.append(l)
	_msg = UiKit.label("", 30, Color(1, 0.9, 0.4), Vector2(px, 616), Vector2(pw, 36))
	add_child(_msg)
	_hint = UiKit.label("Setas: escolher     OK: confirmar     Voltar: sair", 24, Color(0.85, 0.9, 1), Vector2(px, 650), Vector2(pw, 32))
	add_child(_hint)
	visible = false


func open(title: String, sub: String, new_items: Array, start_sel: int = 0) -> void:
	visible = true
	_title.text = title
	_sub.text = sub
	items = new_items
	sel = clampi(start_sel, 0, maxi(items.size() - 1, 0))
	_msg.text = ""
	refresh()


func close() -> void:
	visible = false


func set_sub(txt: String) -> void:
	_sub.text = txt


func show_message(txt: String) -> void:
	_msg.text = txt
	_msg_t = 2.0


func refresh() -> void:
	for k in ROWS:
		var l: Label = _labels[k]
		if k < items.size():
			l.text = str(items[k]["text"])
			l.visible = true
		else:
			l.visible = false
	_hl.position.y = 176.0 + float(sel) * PITCH
	_hl.visible = not items.is_empty()


## Devolve true quando a tela deve fechar.
func update(delta: float) -> bool:
	if _msg_t > 0.0:
		_msg_t -= delta
		if _msg_t <= 0.0:
			_msg.text = ""
	if Input.is_action_just_pressed("nav_up") and sel > 0:
		sel -= 1
		Sound.play("blip")
		refresh()
	elif Input.is_action_just_pressed("nav_down") and sel < items.size() - 1:
		sel += 1
		Sound.play("blip")
		refresh()
	elif Input.is_action_just_pressed("ok") and not items.is_empty():
		_on_ok(items[sel])
	elif Input.is_action_just_pressed("cancel"):
		closed.emit()
		return true
	return false


func _on_ok(item: Dictionary) -> void:
	chosen.emit(str(item["id"]))
