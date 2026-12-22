extends Node2D
## Placar em duas paginas (setas para os lados trocam): 1) podio com as fotos, para quem nao le;
## 2) numeros para os adultos: recorde, melhor de hoje, media e grafico das ultimas partidas.

signal closed

const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0

var _dyn: Node2D
var _page := 0
var _bob: Array = []
var _t := 0.0


func setup() -> void:
	add_child(UiKit.panel(Vector2(20, 12), Vector2(1240, 696), Color(0.13, 0.08, 0.38, 0.95), Color(1, 0.85, 0.3), 7, 44))
	add_child(UiKit.label("Placar", 56, Color(1, 0.85, 0.3), Vector2(0, 20), Vector2(W, 76)))
	add_child(UiKit.hints([["dpad", "Ver mais"], ["back", "Voltar"]], 658))
	_dyn = Node2D.new()
	add_child(_dyn)
	visible = false


func open() -> void:
	visible = true
	_t = 0.0
	_show(0)
	Sound.say_now("op_placar")


func close() -> void:
	visible = false


func _show(page: int) -> void:
	_page = page
	_bob.clear()
	for ch in _dyn.get_children():
		ch.queue_free()
	if page == 0:
		_podium()
	else:
		_fill()
	for k in 2:   # bolinhas das paginas
		_dyn.add_child(UiKit.panel(Vector2(1150.0 + float(k) * 34.0, 48), Vector2(22, 22), Color(1, 0.85, 0.3) if k == page else Color(1, 1, 1, 0.25), Color.WHITE, 2, 11))
	Sound.play("blip")


## Devolve true quando a tela deve fechar.
func update(delta: float = 0.016) -> bool:
	_t += delta
	for k in _bob.size():
		_bob[k][0].position.y = _bob[k][1] - absf(sin(_t * 3.6 + float(k))) * (14.0 if k == 0 else 5.0)
	if Input.is_action_just_pressed("left") or Input.is_action_just_pressed("right"):
		_show(1 - _page)
	elif Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("duck") or Input.is_action_just_pressed("cancel"):
		Sound.play("blip")
		closed.emit()
		return true
	return false


## Podio: quem tem o maior recorde fica no degrau mais alto, com a coroa.
func _podium() -> void:
	var o := range(Players.count())
	o.sort_custom(func(a: int, b: int) -> bool: return Save.best(a) > Save.best(b) or (Save.best(a) == Save.best(b) and a < b))
	var n := o.size()
	var cw := minf(270.0, 1140.0 / float(n))
	var x0 := 640.0 - cw * float(n) / 2.0
	var medal := [Color(1, 0.80, 0.22), Color(0.80, 0.85, 0.93), Color(0.88, 0.56, 0.32)]
	# lugar na tela: 2o, 1o, 3o, 4o...
	var spot := range(n)
	if n > 1:
		spot[0] = 1
		spot[1] = 0
	for k in n:
		var i: int = o[k]
		var cx: float = x0 + cw * (float(spot[k]) + 0.5)
		var h := maxf(156.0, 300.0 - 52.0 * float(k))
		var y := 640.0 - h
		var col: Color = medal[k] if k < 3 else Color(0.55, 0.50, 0.85)
		_dyn.add_child(UiKit.panel(Vector2(cx - cw / 2.0 + 6.0, y), Vector2(cw - 12.0, h), col, Color.WHITE, 5, 24))
		_dyn.add_child(UiKit.label(str(k + 1), 66, Color.WHITE, Vector2(cx - cw / 2.0, y), Vector2(cw, 96)))
		if h > 150.0:
			_dyn.add_child(UiKit.icon("star", Vector2(cx - 74.0, 610), 50))
			_dyn.add_child(UiKit.label(str(Save.best(i)), 38, Color.WHITE, Vector2(cx - 52.0, 584), Vector2(140, 54)))
		else:
			_dyn.add_child(UiKit.label(str(Save.best(i)), 34, Color.WHITE, Vector2(cx - cw / 2.0, 590), Vector2(cw, 46)))
		var who := Node2D.new()
		var d := 142.0 if k == 0 else 124.0
		var ph := Avatars.photo(i, d)
		if ph != null:
			ph.position = Vector2(-d / 2.0, -d)
			who.add_child(ph)
		else:
			var hr := Avatars.build_hero(i, who, true)
			hr["root"].scale = Vector2.ONE * Players.hero_scale(i)
		if k == 0 and Save.best(i) > 0:
			var cr := UiKit.icon("crown", Vector2(0, -d - 12.0), 92)
			who.add_child(cr)
		who.position = Vector2(cx, y - 6.0)
		_dyn.add_child(who)
		_bob.append([who, y - 6.0])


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
			ph.position = Vector2(cx - 46.0, 152.0)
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
