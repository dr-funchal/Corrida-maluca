extends Node2D
## Companheiro: corre atras do heroi, pula junto e junta macas (a coleta e feita pelo Director
## usando center()). O desenho vem de Art.pet_dog(); quando houver arte nova basta trocar o painter.

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")

const FOLLOW_X := 140.0
const GROUND_Y := 596.0

var _tail: Node2D
var _y := 0.0       # altura acima do chao (negativo = no ar)
var _bob := 0.0


func setup() -> void:
	var body := ShapeS.new()
	body.painter = func(c: CanvasItem) -> void: Art.pet_dog(c)
	add_child(body)
	_tail = ShapeS.new()
	_tail.painter = func(c: CanvasItem) -> void: Art.pet_tail(c)
	_tail.position = Vector2(-32, -40)
	add_child(_tail)
	visible = false


func start() -> void:
	visible = true
	_y = 0.0
	position = Vector2(FOLLOW_X, GROUND_Y)


func stop() -> void:
	visible = false


func update(delta: float, hero_y: float, speed: float, t: float) -> void:
	_y = lerpf(_y, hero_y * 0.9, minf(1.0, 7.0 * delta))
	_bob += delta * (8.0 + speed / 80.0)
	var run_bob := 0.0 if _y < -12.0 else absf(sin(_bob)) * 6.0
	position = Vector2(FOLLOW_X, GROUND_Y + _y - run_bob)
	_tail.rotation = sin(t * 14.0) * 0.4


func center() -> Vector2:
	return Vector2(position.x + 20.0, position.y - 40.0)
