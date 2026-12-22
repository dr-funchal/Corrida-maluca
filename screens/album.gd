extends Node2D
## Album de figurinhas de um jogador: icones 3D (as que faltam ficam em sombra). O jogo fala o que fazer
## para ganhar cada uma. Setas movem; OK repete a fala; Voltar fecha.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Achievements = preload("res://data/achievements.gd")

const COLS := 7
const CELL := Vector2(160, 150)
const ORIGIN := Vector2(50, 122)
const STEP := Vector2(170, 160)
const GOLD := Color(1, 0.85, 0.3)
const ICON := {"crown": "crown", "hat": "party"}     # nome da figurinha -> arquivo, quando muda

var _dyn: Node2D
var _cursor := 0
var _cells: Array = []
var _desc: Label
var _player := 0
var _t := 0.0
var _say_t := -1.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(20, 12), Vector2(1240, 696), Color(0.13, 0.08, 0.38, 0.95), GOLD, 7, 44))
	_dyn = Node2D.new()
	add_child(_dyn)
	_desc = UiKit.label("", 30, Color.WHITE, Vector2(40, 606), Vector2(1200, 42))
	add_child(_desc)
	add_child(UiKit.hints([["dpad", "Ver"], ["ok", "Ouvir"], ["back", "Voltar"]], 656))
	visible = false


func open(player: int) -> void:
	_player = player
	visible = true
	_cursor = 0
	for ch in _dyn.get_children():
		ch.queue_free()
	_cells.clear()
	var face := Avatars.photo(player, 84.0)
	if face != null:
		face.position = Vector2(48, 24)
		_dyn.add_child(face)
	var total := Achievements.LIST.size()
	var owned := 0
	for a in Achievements.LIST:
		if Save.has_sticker(player, a["id"]):
			owned += 1
	_dyn.add_child(UiKit.label("Figurinhas", 50, GOLD, Vector2(150, 26), Vector2(420, 70), HORIZONTAL_ALIGNMENT_LEFT))
	# barra: quantas ja tem
	_dyn.add_child(UiKit.panel(Vector2(600, 46), Vector2(500, 36), Color(0.07, 0.04, 0.22), Color.WHITE, 3, 18))
	if owned > 0:
		_dyn.add_child(UiKit.panel(Vector2(604, 50), Vector2(maxf(28.0, 492.0 * float(owned) / float(total)), 28), GOLD, GOLD, 0, 14))
	_dyn.add_child(UiKit.icon("star", Vector2(600, 62), 74))
	_dyn.add_child(UiKit.label("%d/%d" % [owned, total], 34, Color.WHITE, Vector2(1104, 38), Vector2(136, 50)))
	for k in total:
		var a: Dictionary = Achievements.LIST[k]
		var have := Save.has_sticker(player, a["id"])
		var root := Control.new()
		root.position = ORIGIN + Vector2(float(k % COLS), float(k / COLS)) * STEP
		root.size = CELL
		root.pivot_offset = CELL / 2.0
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dyn.add_child(root)
		var col := Color.from_hsv(fmod(0.55 + float(k) * 0.13, 1.0), 0.42, 0.95) if have else Color(0.22, 0.17, 0.42)
		var box := UiKit.panel(Vector2.ZERO, CELL, col, Color.WHITE, 4, 28)
		root.add_child(box)
		var pic := UiKit.icon(ICON.get(a["icon"], a["icon"]), CELL / 2.0, 126)
		if not have:
			pic.modulate = Color(0.07, 0.05, 0.18, 0.85)
		root.add_child(pic)
		# numero da meta, para diferenciar figurinhas com o mesmo desenho
		if int(a["goal"]) > 1 and a["stat"] != "phase":
			root.add_child(UiKit.label(str(a["goal"]), 30, Color.WHITE if have else Color(0.75, 0.72, 0.9), Vector2(78, 104), Vector2(74, 42), HORIZONTAL_ALIGNMENT_RIGHT))
		_cells.append({"root": root, "box": box, "pic": pic, "have": have})
	_move(0)


func close() -> void:
	visible = false


func _move(to: int) -> void:
	_cursor = to
	for k in _cells.size():
		var on := k == to
		var sb: StyleBoxFlat = _cells[k]["box"].get_theme_stylebox("panel")
		sb.border_color = GOLD if on else Color(1, 1, 1, 0.7 if _cells[k]["have"] else 0.2)
		sb.set_border_width_all(8 if on else 4)
		_cells[k]["root"].z_index = 1 if on else 0
	var a: Dictionary = Achievements.LIST[to]
	UiKit.fit(_desc, "%s: %s" % [a["name"], a["desc"]] if _cells[to]["have"] else "Para ganhar: %s" % a["desc"], 30, 1200.0)
	_say_t = 0.22


func update(delta: float) -> bool:
	_t += delta
	if _say_t > 0.0:
		_say_t -= delta
		if _say_t <= 0.0:
			Sound.say_now("fig_" + str(Achievements.LIST[_cursor]["id"]))
	for k in _cells.size():
		var on := k == _cursor
		var r: Control = _cells[k]["root"]
		r.scale = r.scale.lerp(Vector2.ONE * (1.1 if on else 1.0), minf(1.0, 14.0 * delta))
		_cells[k]["pic"].rotation = sin(_t * 5.0) * 0.09 if on else 0.0
	if Input.is_action_just_pressed("cancel"):
		Sound.play("blip")
		closed.emit()
		return true
	if Input.is_action_just_pressed("ok"):
		_say_t = 0.01
		return false
	var n := _cells.size()
	var to := _cursor
	if Input.is_action_just_pressed("left"):
		to -= 1
	elif Input.is_action_just_pressed("right"):
		to += 1
	elif Input.is_action_just_pressed("nav_up"):
		to -= COLS
	elif Input.is_action_just_pressed("nav_down"):
		to += COLS
	if to != _cursor and to >= 0 and to < n:
		Sound.play("blip")
		_move(to)
	return false
