extends Node2D
## Companheiro: corre atras do heroi, pula junto e junta macas (a coleta e feita pelo Director
## usando center()). A figura vem de Costumes.PETS; todos ajudam do mesmo jeito.

const UiKit = preload("res://screens/ui_kit.gd")
const Costumes = preload("res://data/costumes.gd")
const SIZE := 118.0

const FOLLOW_X := 140.0
const GROUND_Y := 596.0

var _spr: Sprite2D
var _y := 0.0       # altura acima do chao (negativo = no ar)
var _bob := 0.0


func setup() -> void:
	_spr = UiKit.icon("pet_toto", Vector2(0, -SIZE * 0.39), SIZE)
	add_child(_spr)
	visible = false


func start(id: String = "toto") -> void:
	_spr.texture = load("res://icones/%s.png" % Costumes.PETS.get(id, "pet_toto"))
	visible = true
	_y = 0.0
	position = Vector2(FOLLOW_X, GROUND_Y)


func stop() -> void:
	visible = false


func update(delta: float, hero_y: float, speed: float, _t: float) -> void:
	_y = lerpf(_y, hero_y * 0.9, minf(1.0, 7.0 * delta))
	_bob += delta * (8.0 + speed / 80.0)
	var run_bob := 0.0 if _y < -12.0 else absf(sin(_bob)) * 6.0
	position = Vector2(FOLLOW_X, GROUND_Y + _y - run_bob)
	# galope: balanca para frente e para tras; no ar aponta para onde vai
	_spr.rotation = -0.18 if _y < -12.0 else sin(_bob * 2.0) * 0.09


func center() -> Vector2:
	return Vector2(position.x + 20.0, position.y - 40.0)
