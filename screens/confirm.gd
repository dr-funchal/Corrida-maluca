extends Node2D
## Pergunta de confirmacao com dois botoes. Comeca sempre no botao seguro (ficar),
## para uma crianca nao sair sem querer. Enquanto esta aberta o main congela o jogo.

signal answered(yes: bool)

const UiKit = preload("res://screens/ui_kit.gd")

var is_open := false
var _yes := false
var _title: Label
var _sub: Label
var _btn: Array = []      # [ficar, sair]
var _lbl: Array = []


func setup() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.02, 0.12, 0.6)
	veil.size = Vector2(1280, 720)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	add_child(UiKit.panel(Vector2(240, 190), Vector2(800, 340), Color(0.12, 0.08, 0.35, 0.97), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("", 56, Color(1, 0.85, 0.3), Vector2(240, 212), Vector2(800, 76))
	add_child(_title)
	_sub = UiKit.label("", 28, Color(0.85, 0.9, 1), Vector2(240, 294), Vector2(800, 44))
	add_child(_sub)
	for i in 2:
		var x := 280.0 + float(i) * 370.0
		var p := UiKit.panel(Vector2(x, 366), Vector2(350, 84), Color.WHITE, Color.WHITE, 6, 30)
		add_child(p)
		_btn.append(p)
		var l := UiKit.label("", 36, Color.WHITE, Vector2(x, 380), Vector2(350, 56))
		add_child(l)
		_lbl.append(l)
	add_child(UiKit.label("Setas: escolher     OK: confirmar", 24, Color(0.85, 0.9, 1), Vector2(240, 474), Vector2(800, 34)))
	visible = false


func open(title: String, sub: String, stay: String, leave: String) -> void:
	_title.text = title
	_sub.text = sub
	_lbl[0].text = stay
	_lbl[1].text = leave
	_yes = false
	is_open = true
	visible = true
	_refresh()
	Sound.play("blip")


func close() -> void:
	is_open = false
	visible = false


func answer(yes: bool) -> void:
	close()
	Sound.play("blip")
	answered.emit(yes)


func _refresh() -> void:
	for i in 2:
		var on := (i == 1) == _yes
		var sb: StyleBoxFlat = _btn[i].get_theme_stylebox("panel")
		var base := Color(0.2, 0.65, 0.35) if i == 0 else Color(0.8, 0.25, 0.3)
		sb.bg_color = base if on else base.darkened(0.55)
		sb.border_color = Color(1, 0.9, 0.4) if on else Color(1, 1, 1, 0.2)


func update() -> void:
	if Input.is_action_just_pressed("left") and _yes:
		_yes = false
		_refresh()
		Sound.play("blip")
	elif Input.is_action_just_pressed("right") and not _yes:
		_yes = true
		_refresh()
		Sound.play("blip")
	elif Input.is_action_just_pressed("ok"):
		answer(_yes)
	elif Input.is_action_just_pressed("cancel"):
		answer(false)
