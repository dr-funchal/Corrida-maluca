extends Node2D
## Album de figurinhas de um jogador. Setas movem o cursor; OK ou Voltar fecham.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const Players = preload("res://data/players.gd")
const Achievements = preload("res://data/achievements.gd")

const W := 1280.0
const COLS := 7

var _dyn: Node2D
var _cursor := 0
var _cells: Array = []
var _frame: Panel
var _desc: Label
var _player := 0


func setup() -> void:
	add_child(UiKit.panel(Vector2(40, 18), Vector2(1200, 684), Color(0.12, 0.08, 0.35, 0.94), Color(1, 0.85, 0.3), 8, 44))
	_dyn = Node2D.new()
	add_child(_dyn)
	_frame = UiKit.panel(Vector2.ZERO, Vector2(160, 140), Color(1, 0.85, 0.3, 0.18), Color(1, 0.85, 0.3), 5, 24)
	add_child(_frame)
	_desc = UiKit.label("", 32, Color.WHITE, Vector2(60, 598), Vector2(1160, 50))
	add_child(_desc)
	add_child(UiKit.label("Setas: ver     Voltar: sair", 26, Color(0.85, 0.9, 1), Vector2(0, 652), Vector2(W, 36)))
	visible = false


func open(player: int) -> void:
	_player = player
	visible = true
	_cursor = 0
	for ch in _dyn.get_children():
		ch.queue_free()
	_cells.clear()
	var owned := 0
	for a in Achievements.LIST:
		if Save.has_sticker(player, a["id"]):
			owned += 1
	_dyn.add_child(UiKit.label("Figurinhas de %s: %d de %d" % [Players.name_of(player), owned, Achievements.LIST.size()], 48, Color(1, 0.85, 0.3), Vector2(0, 28), Vector2(W, 64)))
	for k in Achievements.LIST.size():
		var a: Dictionary = Achievements.LIST[k]
		var col := k % COLS
		var row := k / COLS
		var cx := 60.0 + 83.0 + float(col) * 165.0
		var cy := 150.0 + float(row) * 150.0
		var have := Save.has_sticker(player, a["id"])
		var icon := ShapeS.new()
		var iname: String = a["icon"]
		icon.painter = func(c: CanvasItem) -> void: Art.sticker_icon(c, iname)
		icon.position = Vector2(cx, cy)
		icon.scale = Vector2(1.25, 1.25)
		if not have:
			icon.modulate = Color(0.12, 0.1, 0.25, 0.9)
		_dyn.add_child(icon)
		_dyn.add_child(UiKit.label(a["name"] if have else "?", 20, Color.WHITE if have else Color(0.6, 0.6, 0.8), Vector2(cx - 82.0, cy + 50.0), Vector2(164.0, 30)))
		_cells.append(Vector2(cx, cy))
	_move()
	Sound.play("blip")


func close() -> void:
	visible = false


func _move() -> void:
	var p: Vector2 = _cells[_cursor]
	_frame.position = p - Vector2(80, 62)
	var a: Dictionary = Achievements.LIST[_cursor]
	_desc.text = ("%s: %s" % [a["name"], a["desc"]]) if Save.has_sticker(_player, a["id"]) else "Como ganhar: %s" % a["desc"]


func update(_delta: float) -> bool:
	var n := _cells.size()
	if Input.is_action_just_pressed("left") and _cursor > 0:
		_cursor -= 1
		_move()
	elif Input.is_action_just_pressed("right") and _cursor < n - 1:
		_cursor += 1
		_move()
	elif Input.is_action_just_pressed("nav_up") and _cursor - COLS >= 0:
		_cursor -= COLS
		_move()
	elif Input.is_action_just_pressed("nav_down") and _cursor + COLS < n:
		_cursor += COLS
		_move()
	elif Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("ok"):
		Sound.play("blip")
		closed.emit()
		return true
	return false
