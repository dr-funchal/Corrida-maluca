extends Node2D
## Pergunta de confirmacao com dois botoes grandes de figura: jogar (verde) ou porta (vermelho).
## Comeca sempre no botao seguro (ficar), para uma crianca nao sair sem querer. Enquanto esta aberta o main congela o jogo.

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
	veil.color = Color(0.03, 0.02, 0.12, 0.65)
	veil.size = Vector2(1280, 720)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	add_child(UiKit.panel(Vector2(240, 90), Vector2(800, 540), Color(0.13, 0.08, 0.38, 0.98), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("", 54, Color(1, 0.85, 0.3), Vector2(260, 108), Vector2(760, 74))
	add_child(_title)
	_sub = UiKit.label("", 26, Color(0.85, 0.9, 1), Vector2(260, 182), Vector2(760, 40))
	add_child(_sub)
	for i in 2:
		var p := UiKit.panel(Vector2(290.0 + float(i) * 365.0, 246), Vector2(335, 300), Color.WHITE, Color.WHITE, 6, 40)
		add_child(p)
		p.add_child(UiKit.icon(["jogar", "sair"][i], Vector2(167, 122), 200))
		_btn.append(p)
		var l := UiKit.label("", 36, Color.WHITE, Vector2(10, 232), Vector2(315, 56))
		p.add_child(l)
		_lbl.append(l)
	add_child(UiKit.hints([["dpad", "Escolher"], ["ok", "Confirmar"]], 568))
	visible = false


func open(title: String, sub: String, stay: String, leave: String) -> void:
	UiKit.fit(_title, title, 54, 760.0)
	UiKit.fit(_sub, sub, 26, 760.0)
	UiKit.fit(_lbl[0], stay, 36, 315.0)
	UiKit.fit(_lbl[1], leave, 36, 315.0)
	_yes = false
	is_open = true
	visible = true
	_refresh()
	Sound.play("blip")
	Sound.say_now("op_quer_sair")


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
		var base := Color(0.16, 0.50, 0.36) if i == 0 else Color(0.78, 0.25, 0.42)
		sb.bg_color = base.lightened(0.1) if on else base.darkened(0.5)
		sb.border_color = Color(1, 0.9, 0.4) if on else Color(1, 1, 1, 0.25)
		sb.set_border_width_all(10 if on else 4)
		_btn[i].scale = Vector2.ONE * (1.05 if on else 0.92)


func _pick(yes: bool) -> void:
	_yes = yes
	_refresh()
	Sound.play("blip")
	Sound.say_now("op_sair" if yes else "op_ficar")


func update() -> void:
	if Input.is_action_just_pressed("left") and _yes:
		_pick(false)
	elif Input.is_action_just_pressed("right") and not _yes:
		_pick(true)
	elif Input.is_action_just_pressed("ok"):
		answer(_yes)
	elif Input.is_action_just_pressed("cancel"):
		answer(false)
