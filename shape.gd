extends Node2D
## No generico: desenha uma vez (via 'painter') e depois so se move.
## Isso evita redesenhar tudo a cada quadro, importante para o Fire TV Stick.

var painter: Callable = Callable()


func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
