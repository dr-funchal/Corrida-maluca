extends Node2D
## Grade de cartoes grandes com figura (setas escolhem nas 4 direcoes, OK confirma, Voltar fecha).
## Feita para quem ainda nao le: cada cartao tem um icone 3D e o jogo fala o nome dele em voz alta.
## Item: {id, icon ou photo, text, col, say, desc, lock, check, off, price, enough, extra: [icone, numero]}

signal chosen(id: String)
signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0
const GOLD := Color(1, 0.85, 0.3)
const SAY_WAIT := 0.22          # espera a crianca parar num cartao antes de falar

var sel := 0
var cols := 5
var card := Vector2(222, 236)
var origin := Vector2(51, 118)
var gap := 17.0
var back_text := "Voltar"
var rows_shown := 0          # 0 = todas; senao a grade rola e mostra setas de "tem mais"
var items: Array = []
var _dyn: Node2D
var _title: Label
var _desc: Label
var _face: Control
var _more: Array = []        # setas [para cima, para baixo]
var _cards: Array = []       # [{root, box, pic}]
var _t := 0.0
var _top := 0
var _say_t := -1.0
var _msg_t := 0.0
var _shake := 0.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(20, 12), Vector2(1240, 696), Color(0.13, 0.08, 0.38, 0.95), GOLD, 7, 44))
	_title = UiKit.label("", 50, GOLD, Vector2(150, 26), Vector2(980, 70))
	add_child(_title)
	_dyn = Node2D.new()
	if rows_shown > 0:
		var view := Control.new()
		view.clip_contents = true
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.position = Vector2(28, origin.y - 14.0)
		view.size = Vector2(origin.x - 28.0 + float(cols) * (card.x + gap) + 6.0, float(rows_shown) * (card.y + gap) + 14.0)
		add_child(view)
		var inner := Node2D.new()
		inner.position = -view.position
		view.add_child(inner)
		inner.add_child(_dyn)
		for k in 2:
			var ar := UiKit.icon("seta", Vector2(view.position.x + view.size.x / 2.0, view.position.y + (16.0 if k == 0 else view.size.y - 16.0)), 74)
			ar.flip_v = k == 0
			add_child(ar)
			_more.append([ar, ar.position.y])
	else:
		add_child(_dyn)
	_desc = UiKit.label("", 30, Color.WHITE, Vector2(40, 612), Vector2(1200, 42))
	add_child(_desc)
	add_child(UiKit.hints([["dpad", "Escolher"], ["ok", "Confirmar"], ["back", back_text]], 656))
	visible = false


func open(title: String, new_items: Array, start_sel: int = 0, who: int = -1) -> void:
	visible = true
	_title.text = title
	if _face != null:
		_face.queue_free()
		_face = null
	if who >= 0:
		_face = Avatars.photo(who, 84.0)
		if _face != null:
			_face.position = Vector2(48, 24)
			add_child(_face)
	items = new_items
	sel = clampi(start_sel, 0, maxi(items.size() - 1, 0))
	_msg_t = 0.0
	_top = 0
	_dyn.position.y = 0.0
	refresh()
	_select()


func close() -> void:
	visible = false


## Recado curto na linha de baixo (e o cartao treme, para quem nao le).
func show_message(txt: String, voice: String = "") -> void:
	_desc.text = txt
	_desc.add_theme_color_override("font_color", GOLD)
	_msg_t = 2.6
	_shake = 0.45
	_say_t = -1.0
	if voice != "":
		Sound.say_now(voice)


## Refaz os cartoes a partir de 'items'.
func refresh() -> void:
	for ch in _dyn.get_children():
		ch.queue_free()
	_cards.clear()
	for k in items.size():
		_cards.append(_make(items[k], origin + Vector2(float(k % cols) * (card.x + gap), float(k / cols) * (card.y + gap))))
	_paint()


func _make(it: Dictionary, pos: Vector2) -> Dictionary:
	var root := Control.new()
	root.position = pos
	root.size = card
	root.pivot_offset = card / 2.0
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dyn.add_child(root)
	var box := UiKit.panel(Vector2.ZERO, card, it.get("col", Color(0.4, 0.4, 0.8)), Color.WHITE, 5, 32)
	root.add_child(box)
	var dim: bool = it.get("lock", false) or it.get("off", false)
	var d := minf(card.x - 26.0, card.y - 74.0)
	var mid := Vector2(card.x / 2.0, 12.0 + d / 2.0)
	var pic: Node2D = Node2D.new()
	pic.position = mid
	root.add_child(pic)
	if it.has("photo"):
		var ph := Avatars.photo(it["photo"], d - 16.0)
		if ph != null:
			ph.position = Vector2.ONE * -(d - 16.0) / 2.0
			pic.add_child(ph)
		else:
			var h := Avatars.build_hero(it["photo"], pic, true)
			h["root"].position = Vector2(0, d * 0.45)
			h["root"].scale = Vector2.ONE * Players.hero_scale(it["photo"])
	else:
		pic.add_child(UiKit.icon(it["icon"], Vector2.ZERO, d))
	if dim:
		pic.modulate = Color(0.45, 0.42, 0.6)
	if it.has("price"):
		_price(root, it)
	else:
		var l := UiKit.label("", 27, Color.WHITE, Vector2(8, card.y - 54.0), Vector2(card.x - 16.0, 44))
		UiKit.fit(l, it["text"], 27, card.x - 16.0)
		root.add_child(l)
	if it.get("lock", false):
		root.add_child(UiKit.icon("cadeado", mid + Vector2(0, 8), 96))
	if it.get("check", false):
		root.add_child(UiKit.icon("certo", Vector2(card.x - 30.0, 32), 66))
	if it.has("extra"):
		var e: Array = it["extra"]
		root.add_child(UiKit.panel(Vector2(card.x - 104.0, card.y - 112.0), Vector2(98, 50), Color(0.13, 0.08, 0.38, 0.95), Color.WHITE, 3, 25))
		root.add_child(UiKit.icon(e[0], Vector2(card.x - 78.0, card.y - 87.0), 44))
		root.add_child(UiKit.label(str(e[1]), 27, Color.WHITE, Vector2(card.x - 56.0, card.y - 107.0), Vector2(46, 38)))
	return {"root": root, "box": box, "pic": pic}


## Etiqueta de preco: maca e numero; verde quando da para comprar.
func _price(root: Control, it: Dictionary) -> void:
	var ok: bool = it.get("enough", false)
	var y := card.y - 58.0
	root.add_child(UiKit.panel(Vector2(18, y), Vector2(card.x - 36.0, 48), Color(0.22, 0.66, 0.34) if ok else Color(0.36, 0.33, 0.48), Color.WHITE, 3, 24))
	root.add_child(UiKit.icon("apple", Vector2(48, y + 23.0), 44))
	root.add_child(UiKit.label(str(it["price"]), 30, Color.WHITE, Vector2(66, y + 2.0), Vector2(card.x - 96.0, 42)))


func _paint() -> void:
	for k in _cards.size():
		var on: bool = k == sel
		var c: Color = items[k].get("col", Color(0.4, 0.4, 0.8))
		var sb: StyleBoxFlat = _cards[k]["box"].get_theme_stylebox("panel")
		sb.bg_color = c.lightened(0.18) if on else c.darkened(0.12)
		sb.border_color = GOLD if on else Color(1, 1, 1, 0.35)
		sb.set_border_width_all(9 if on else 4)
		_cards[k]["root"].z_index = 1 if on else 0


func _select() -> void:
	_paint()
	_desc.add_theme_color_override("font_color", Color.WHITE)
	_msg_t = 0.0
	if items.is_empty():
		return
	UiKit.fit(_desc, items[sel].get("desc", ""), 30, 1200.0)
	_say_t = SAY_WAIT


func _move(to: int) -> void:
	if to == sel or to < 0 or to >= items.size():
		return
	sel = to
	Sound.play("blip")
	_select()


## Rola para o cartao escolhido ficar a vista; as setas dizem se ha mais em cima ou embaixo.
func _scroll(delta: float) -> void:
	var rows := (items.size() + cols - 1) / cols
	var row := sel / cols
	_top = clampi(_top, maxi(0, row - rows_shown + 1), mini(row, maxi(0, rows - rows_shown)))
	_dyn.position.y = lerpf(_dyn.position.y, -float(_top) * (card.y + gap), minf(1.0, 12.0 * delta))
	for k in 2:
		_more[k][0].visible = _top > 0 if k == 0 else _top < rows - rows_shown
		_more[k][0].position.y = _more[k][1] + sin(_t * 6.0) * 5.0


## Devolve true quando a tela deve fechar.
func update(delta: float) -> bool:
	_t += delta
	_shake = maxf(0.0, _shake - delta)
	if _say_t > 0.0:
		_say_t -= delta
		if _say_t <= 0.0 and not items.is_empty():
			Sound.say_now(items[sel].get("say", ""))
	if _msg_t > 0.0:
		_msg_t -= delta
		if _msg_t <= 0.0:
			_desc.add_theme_color_override("font_color", Color.WHITE)
			_desc.text = items[sel].get("desc", "")
	for k in _cards.size():
		var on: bool = k == sel
		var r: Control = _cards[k]["root"]
		r.scale = r.scale.lerp(Vector2.ONE * (1.07 if on else 0.97), minf(1.0, 14.0 * delta))
		r.rotation = sin(_t * 60.0) * 0.05 if on and _shake > 0.0 else 0.0
		var p: Node2D = _cards[k]["pic"]
		p.rotation = sin(_t * 5.0) * 0.07 if on else 0.0
	if rows_shown > 0:
		_scroll(delta)
	if Input.is_action_just_pressed("cancel"):
		Sound.play("blip")
		closed.emit()
		return true
	if Input.is_action_just_pressed("ok"):
		if not items.is_empty():
			_on_ok(items[sel])
	elif Input.is_action_just_pressed("left"):
		_move(sel - 1)
	elif Input.is_action_just_pressed("right"):
		_move(sel + 1)
	elif Input.is_action_just_pressed("nav_up"):
		if sel >= cols:
			_move(sel - cols)
	elif Input.is_action_just_pressed("nav_down"):
		if sel / cols < (items.size() - 1) / cols:
			_move(mini(sel + cols, items.size() - 1))
	return false


func _on_ok(item: Dictionary) -> void:
	chosen.emit(str(item["id"]))
