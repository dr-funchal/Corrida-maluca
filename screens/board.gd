extends Node2D
## Placar comparativo de todos os jogadores: recorde, melhor de hoje, media e grafico das ultimas partidas.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0

var _dyn: Node2D


func setup() -> void:
	add_child(UiKit.panel(Vector2(40, 18), Vector2(1200, 684), Color(0.12, 0.08, 0.35, 0.9), Color(1, 0.85, 0.3), 8, 44))
	add_child(UiKit.label("Placar", 64, Color(1, 0.85, 0.3), Vector2(0, 26), Vector2(W, 80)))
	add_child(UiKit.label("Aperte qualquer botão para voltar", 28, Color(0.85, 0.9, 1), Vector2(0, 658), Vector2(W, 40)))
	_dyn = Node2D.new()
	add_child(_dyn)
	visible = false


func open() -> void:
	visible = true
	for ch in _dyn.get_children():
		ch.queue_free()
	_fill()
	Sound.play("blip")


func close() -> void:
	visible = false


## Devolve true quando algum botao foi apertado (a tela deve fechar).
func update() -> bool:
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("duck") or Input.is_action_just_pressed("left") or Input.is_action_just_pressed("right"):
		Sound.play("blip")
		closed.emit()
		return true
	return false


func _fill() -> void:
	var n := Players.count()
	# quem esta na frente
	var top := 0
	var tie := false
	for i in n:
		if Save.best(i) > Save.best(top):
			top = i
			tie = false
		elif i != top and Save.best(i) == Save.best(top):
			tie = true
	var lead := "Ainda ninguém jogou. Vamos correr!"
	if Save.best(top) > 0:
		lead = "Empate no recorde: %d pontos!" % Save.best(top) if tie else "%s está na frente com %d pontos!" % [Players.name_of(top), Save.best(top)]
	_dyn.add_child(UiKit.label(lead, 36, Color.WHITE, Vector2(0, 100), Vector2(W, 50)))
	# escala unica para comparar todos
	var maxv := 1
	for i in n:
		for e in Save.recent(i, 10):
			maxv = maxi(maxv, int(e[0]))
	var colw := 1160.0 / float(n)
	for i in n:
		var cx := 40.0 + 20.0 + colw * (float(i) + 0.5)
		var col: Color = Players.color_of(i)
		var ph := Avatars.photo(i, 92.0)
		if ph != null:
			ph.position = Vector2(cx - 46.0, 150.0)
			_dyn.add_child(ph)
		_dyn.add_child(UiKit.label(Players.name_of(i), 40, col.lightened(0.35), Vector2(cx - colw / 2.0, 246.0), Vector2(colw, 56)))
		var rec := Save.recent(i, 10)
		var sum := 0
		for e in rec:
			sum += int(e[0])
		var avg := int(round(float(sum) / float(maxi(1, rec.size()))))
		var lines := [
			"Recorde: %d" % Save.best(i),
			"Hoje: %d" % Save.best_today(i),
			"Média (10): %d" % avg,
			"Partidas: %d · Fase: %d" % [Save.history(i).size(), Save.best_phase(i)],
		]
		for k in lines.size():
			_dyn.add_child(UiKit.label(lines[k], 26, Color.WHITE, Vector2(cx - colw / 2.0 + 10.0, 306.0 + float(k) * 34.0), Vector2(colw, 36), HORIZONTAL_ALIGNMENT_LEFT))
		# grafico (a partida mais nova fica a direita)
		var best_i := Save.best(i)
		var bw := 20.0
		var gap := 5.0
		var x0 := cx - (10.0 * (bw + gap)) / 2.0
		for k in rec.size():
			var v := int(rec[k][0])
			var hgt := maxf(5.0, 120.0 * float(v) / float(maxv))
			var bar := ColorRect.new()
			var is_rec := (v == best_i and v > 0)
			bar.color = Color(1.0, 0.85, 0.2) if is_rec else col
			bar.position = Vector2(x0 + float(k) * (bw + gap), 622.0 - hgt)
			bar.size = Vector2(bw, hgt)
			_dyn.add_child(bar)
			_dyn.add_child(UiKit.label(str(v), 15, Color.WHITE, Vector2(x0 + float(k) * (bw + gap) - 8.0, 622.0 - hgt - 22.0), Vector2(bw + 16.0, 22.0)))
		var base := ColorRect.new()
		base.color = Color(1, 1, 1, 0.5)
		base.position = Vector2(x0 - 3.0, 622.0)
		base.size = Vector2(10.0 * (bw + gap) + 1.0, 3.0)
		_dyn.add_child(base)
		_dyn.add_child(UiKit.label("Últimas partidas", 18, Color(0.85, 0.9, 1), Vector2(cx - colw / 2.0, 626.0), Vector2(colw, 24)))
