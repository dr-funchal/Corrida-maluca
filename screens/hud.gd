extends Node2D
## Interface durante a corrida: foto, coracoes, pontos, combo, fase, barra do superpoder e avisos.

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")

const W := 1280.0
const MAX_LIVES := 5

var _hearts: Array = []
var _photos: Array = []
var _score: Label
var _mult: Label
var _phase: Label
var _banner: Label
var _tip: Label
var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _banner_t := 0.0
var _banner_dur := 1.4
var _last_score := ""
var _apples: Label
var _goal: Label
var _toast: Label
var _toast_t := 0.0
var _practice: Label
var _boss_label: Label
var _boss_pips: Array = []
# barra da fase (aventura): heroi andando ate a bandeira ou o castelo, e as 3 missoes
const BAR_X := 470.0
const BAR_W := 380.0
var _track: Node2D
var _track_fill: ColorRect
var _track_dot: Node2D
var _track_end: Node2D
var _track_boss := false
var _mini: Array = []        # rostos pequenos, um por jogador
var _goals: Array = []       # icones das missoes: bandeira, maca, escudo
var _goal_apples: Label


func setup() -> void:
	for i in Players.count():
		var p := Avatars.photo(i, 72.0)
		if p != null:
			p.position = Vector2(18, 20)
			p.visible = false
			add_child(p)
		_photos.append(p)
	for i in MAX_LIVES:
		var h := ShapeS.new()
		h.painter = func(c: CanvasItem) -> void: Art.heart(c)
		h.position = Vector2(152 + i * 64, 58)
		h.scale = Vector2(0.95, 0.95)
		add_child(h)
		_hearts.append(h)
	_score = UiKit.label("0", 60, Color(1, 0.95, 0.5), Vector2(700, 14), Vector2(540, 80), HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(_score)
	_bar_bg = ColorRect.new()
	_bar_bg.color = Color(0.1, 0.05, 0.3, 0.45)
	_bar_bg.position = Vector2(34, 100)
	_bar_bg.size = Vector2(320, 20)
	add_child(_bar_bg)
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color(1.0, 0.85, 0.2)
	_bar_fill.position = Vector2(37, 103)
	_bar_fill.size = Vector2(314, 14)
	add_child(_bar_fill)
	_phase = UiKit.label("", 30, Color.WHITE, Vector2(28, 126), Vector2(420, 40), HORIZONTAL_ALIGNMENT_LEFT)
	add_child(_phase)
	_mult = UiKit.label("", 44, Color(1.0, 0.8, 0.3), Vector2(700, 76), Vector2(540, 56), HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(_mult)
	_apples = UiKit.label("", 30, Color(1, 0.6, 0.6), Vector2(700, 122), Vector2(540, 40), HORIZONTAL_ALIGNMENT_RIGHT)
	add_child(_apples)
	_goal = UiKit.label("", 28, Color(1, 0.92, 0.4), Vector2(28, 162), Vector2(900, 38), HORIZONTAL_ALIGNMENT_LEFT)
	add_child(_goal)
	_toast = UiKit.label("", 46, Color.WHITE, Vector2(0, 268), Vector2(W, 60))
	add_child(_toast)
	_practice = UiKit.label("MODO TREINO: ninguém bate!", 40, Color(0.55, 0.95, 1.0), Vector2(0, 100), Vector2(W, 54))
	_practice.visible = false
	add_child(_practice)
	_boss_label = UiKit.label("CHEFÃO", 28, Color(1, 0.55, 0.45), Vector2(440, 104), Vector2(400, 34))
	_boss_label.visible = false
	add_child(_boss_label)
	for i in 5:
		var pip := ColorRect.new()
		pip.size = Vector2(46, 14)
		pip.position = Vector2(640.0, 138)
		pip.visible = false
		add_child(pip)
		_boss_pips.append(pip)
	_build_track()
	_banner = UiKit.label("", 84, Color(1, 0.92, 0.3), Vector2(0, 160), Vector2(W, 110))
	_banner.pivot_offset = Vector2(W / 2.0, 55)
	add_child(_banner)
	_tip = UiKit.label("Botão A pula!   Seta para baixo abaixa!", 40, Color.WHITE, Vector2(0, 640), Vector2(W, 60))
	add_child(_tip)
	visible = false


## Prepara a interface para uma corrida nova do jogador 'player'.
func start(player: int, phase_text: String) -> void:
	visible = true
	for i in _photos.size():
		if _photos[i] != null:
			_photos[i].visible = (i == player)
	var off := 90.0 if Avatars.has_photo(player) else 0.0
	for i in MAX_LIVES:
		_hearts[i].position.x = 62.0 + off + float(i) * 64.0
	_phase.text = phase_text
	_goal.text = ""
	_practice.visible = false
	set_boss(-1)
	_track.visible = false
	for i in _mini.size():
		_mini[i].visible = i == player
	_toast.text = ""
	_banner.text = ""
	_banner_t = 0.0
	_bar_bg.visible = false
	_bar_fill.visible = false
	_tip.visible = true
	_last_score = ""


func stop() -> void:
	_tip.visible = false
	_bar_bg.visible = false
	_bar_fill.visible = false


func set_phase_text(txt: String) -> void:
	_phase.text = txt


## Mostra a vida do chefao. hp < 0 esconde.
func set_boss(hp: int, max_hp: int = 3) -> void:
	_boss_label.visible = hp >= 0
	for i in _boss_pips.size():
		var pip: ColorRect = _boss_pips[i]
		pip.visible = hp >= 0 and i < max_hp
		pip.position.x = 640.0 + (float(i) - float(max_hp) / 2.0) * 62.0 + 8.0
		pip.color = Color(1.0, 0.35, 0.3) if i < hp else Color(0.25, 0.2, 0.4, 0.7)


func set_practice(on: bool) -> void:
	_practice.visible = on


func set_goal(txt: String) -> void:
	_goal.text = txt


## Aviso curto no meio da tela (menor que o banner).
func toast(txt: String, dur: float = 2.2) -> void:
	_toast.text = txt
	_toast_t = dur


func hide_tip() -> void:
	_tip.visible = false


func show_banner(txt: String, dur: float = 1.4) -> void:
	_banner.text = txt
	_banner_dur = dur
	_banner_t = dur
	_banner.modulate.a = 1.0


## super_frac: 0 esconde a barra; 0..1 mostra o quanto resta do superpoder.
func update_stats(lives: int, score: float, mult: int, super_frac: float, t: float, apples: int = 0) -> void:
	_apples.text = ("Maçãs: %d" % apples) if apples > 0 else ""
	_mult.text = ("Combo x%d" % mult) if mult > 1 else ""
	var txt := str(int(score))
	if txt != _last_score:
		_last_score = txt
		_score.text = txt
	for i in MAX_LIVES:
		var h: Node2D = _hearts[i]
		if i < lives:
			h.modulate = Color.WHITE
			h.scale = Vector2.ONE * (0.95 + 0.04 * sin(t * 6.0 + float(i)))
		else:
			h.modulate = Color(0.2, 0.15, 0.4, 0.45)
			h.scale = Vector2(0.85, 0.85)
	var on := super_frac > 0.0
	_bar_bg.visible = on
	_bar_fill.visible = on
	_bar_fill.size.x = 314.0 * clampf(super_frac, 0.0, 1.0)


func tick(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		if _toast_t <= 0.0:
			_toast.text = ""
	_banner_t -= delta
	if _banner_t <= 0.0:
		_banner.text = ""
		return
	var k := clampf(_banner_t / _banner_dur, 0.0, 1.0)
	var sc := 1.0 + 0.25 * sin(minf(1.0, (_banner_dur - _banner_t) * 4.0) * PI)
	_banner.scale = Vector2(sc, sc)
	_banner.modulate.a = minf(1.0, k * 3.0)


# ------------------------------------------------------ barra da fase (aventura)

func _build_track() -> void:
	_track = Node2D.new()
	add_child(_track)
	_track.add_child(UiKit.panel(Vector2(BAR_X - 6.0, 34), Vector2(BAR_W + 12.0, 24), Color(0.1, 0.05, 0.3, 0.55), Color(1, 1, 1, 0.8), 3, 12))
	_track_fill = ColorRect.new()
	_track_fill.color = Color(0.35, 0.88, 0.45)
	_track_fill.position = Vector2(BAR_X, 40)
	_track_fill.size = Vector2(0, 12)
	_track.add_child(_track_fill)
	_track_end = ShapeS.new()
	_track_end.painter = func(c: CanvasItem) -> void: Art.sticker_icon(c, "trophy" if _track_boss else "flag")
	_track_end.position = Vector2(BAR_X + BAR_W + 14.0, 36)
	_track_end.scale = Vector2(0.62, 0.62)
	_track.add_child(_track_end)
	_track_dot = Node2D.new()
	_track.add_child(_track_dot)
	for i in Players.count():
		var p: Node = Avatars.photo(i, 46.0)
		if p != null:
			p.position = Vector2(-23, -23)
		else:
			p = ShapeS.new()
			var col := Players.color_of(i)
			p.painter = func(c: CanvasItem) -> void:
				c.draw_circle(Vector2.ZERO, 18.0, Color.WHITE)
				c.draw_circle(Vector2.ZERO, 14.0, col)
		_track_dot.add_child(p)
		_mini.append(p)
	for i in 3:
		var ic := ShapeS.new()
		var iname: String = ["flag", "apple", "shield"][i]
		ic.painter = func(c: CanvasItem) -> void: Art.sticker_icon(c, iname)
		ic.position = Vector2(540.0 + float([0, 70, 220][i]), 86)
		ic.scale = Vector2(0.56, 0.56)
		_track.add_child(ic)
		_goals.append(ic)
	_goal_apples = UiKit.label("", 28, Color.WHITE, Vector2(636, 66), Vector2(110, 34), HORIZONTAL_ALIGNMENT_LEFT)
	_track.add_child(_goal_apples)
	_track.visible = false


func start_track(boss_phase: bool) -> void:
	_track.visible = true
	_track_boss = boss_phase
	_track_end.queue_redraw()
	_goals[0].modulate = Color(0.25, 0.2, 0.4, 0.75)


## frac 0..1 do caminho; macas da fase, meta e se ainda nao bateu.
func update_track(frac: float, apples: int, goal: int, clean: bool) -> void:
	var w := BAR_W * clampf(frac, 0.0, 1.0)
	_track_fill.size.x = w
	_track_dot.position = Vector2(BAR_X + w, 46)
	var off := Color(0.25, 0.2, 0.4, 0.75)
	_goal_apples.text = "%d/%d" % [mini(apples, goal), goal]
	_goals[1].modulate = Color.WHITE if apples >= goal else Color(1, 1, 1, 0.55)
	_goals[2].modulate = Color.WHITE if clean else off
	if frac >= 1.0:
		_goals[0].modulate = Color.WHITE
