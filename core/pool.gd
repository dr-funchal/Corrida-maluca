extends RefCounted
## Reaproveitamento de nos: em vez de criar e destruir um no por obstaculo/maca/particula,
## devolvemos o no para a fila e o usamos de novo. Evita coleta de lixo e picos de tempo no stick.
## A 'key' identifica o tipo (cada tipo tem sempre o mesmo desenho).

var _free: Dictionary = {}


## Pega um no livre do tipo 'key' ou cria um novo com 'factory' (func() -> Node2D) sob 'parent'.
func acquire(key: String, parent: Node, factory: Callable) -> Node2D:
	var arr: Array = _free.get(key, [])
	var n: Node2D
	if arr.is_empty():
		n = factory.call()
		parent.add_child(n)
	else:
		n = arr.pop_back()
	n.visible = true
	n.rotation = 0.0
	n.scale = Vector2.ONE
	n.modulate = Color.WHITE
	return n


func release(key: String, n: Node2D) -> void:
	n.visible = false
	if not _free.has(key):
		_free[key] = []
	_free[key].append(n)


func free_count() -> int:
	var c := 0
	for k in _free:
		c += _free[k].size()
	return c
