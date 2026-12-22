extends Node2D
## Cartao de "fase completa" com as 3 estrelas da missao: chegar ao fim, juntar macas e nao bater.

const UiKit = preload("res://screens/ui_kit.gd")
const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")

const ICONS := ["flag", "apple", "shield"]

var _title: Label
var _stars: Array = []
var _labels: Array = []
var _bits := 0
var _t := 0.0
var _played := 0


func setup() -> void:
	add_child(UiKit.panel(Vector2(260, 130), Vector2(760, 330), Color(0.12, 0.08, 0.35, 0.86), Color(1, 0.85, 0.3), 8, 44))
	_title = UiKit.label("", 54, Color(1, 0.88, 0.35), Vector2(260, 142), Vector2(760, 74))
	add_child(_title)
	for i in 3:
		var x := 400.0 + float(i) * 240.0
		var st := ShapeS.new()
		st.painter = func(c: CanvasItem) -> void: Art.star(c)
		st.position = Vector2(x, 290)
		add_child(st)
		_stars.append(st)
		var ic := ShapeS.new()
		var iname: String = ICONS[i]
		ic.painter = func(c: CanvasItem) -> void: Art.sticker_icon(c, iname)
		ic.position = Vector2(x - 66.0, 398)
		ic.scale = Vector2(0.6, 0.6)
		add_child(ic)
		var l := UiKit.label("", 28, Color.WHITE, Vector2(x - 40.0, 378), Vector2(150, 40), HORIZONTAL_ALIGNMENT_LEFT)
		add_child(l)
		_labels.append(l)
	visible = false


## bits: 1 chegou | 2 macas | 4 sem bater
func open(title: String, bits: int, apples: int, goal: int) -> void:
	_title.text = title
	_bits = bits
	_t = 0.0
	_played = 0
	_labels[0].text = "Chegou!"
	_labels[1].text = "%d de %d" % [apples, goal]
	_labels[2].text = "Sem bater" if bits & 4 != 0 else "Bateu"
	visible = true
	update(0.0)


func close() -> void:
	visible = false


func update(delta: float) -> void:
	_t += delta
	for i in 3:
		var won := _bits & (1 << i) != 0
		var k := clampf((_t - 0.35 - float(i) * 0.4) / 0.3, 0.0, 1.0)
		var st: Node2D = _stars[i]
		if won and k > 0.0:
			if _played <= i:
				_played = i + 1
				Sound.play("combo")
			var s := 1.8 * k + 0.5 * sin(k * PI)
			st.scale = Vector2(s, s)
			st.modulate = Color.WHITE
		else:
			st.scale = Vector2(1.5, 1.5)
			st.modulate = Color(0.12, 0.1, 0.25, 0.7)
