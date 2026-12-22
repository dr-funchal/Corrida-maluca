extends RefCounted
## Pecas de interface reutilizaveis pelas telas (rotulo com contorno e painel arredondado).


static func label(txt: String, size: int, col: Color, pos: Vector2, sz: Vector2, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = pos
	l.size = sz
	l.horizontal_alignment = align as HorizontalAlignment
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.16, 0.10, 0.34))
	l.add_theme_constant_override("outline_size", maxi(4, size / 8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func panel(pos: Vector2, sz: Vector2, bg: Color, border: Color, bw: int, radius: int) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	p.add_theme_stylebox_override("panel", sb)
	p.position = pos
	p.size = sz
	p.pivot_offset = sz / 2.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Troca o texto e diminui a letra so o necessario para caber em 'width', sem passar de 'size'.
static func fit(l: Label, txt: String, size: int, width: float) -> void:
	var f := l.get_theme_font("font")
	var s := size
	while s > 18 and f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x + float(maxi(4, s / 8)) * 2.0 > width:
		s -= 2
	l.add_theme_font_size_override("font_size", s)
	l.add_theme_constant_override("outline_size", maxi(4, s / 8))
	l.text = txt
	l.size.x = width


## Icone 3D de icones/<nome>.png encaixado num quadrado de lado d, centrado em 'center'.
static func icon(id: String, center: Vector2, d: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://icones/%s.png" % id)
	s.position = center
	s.scale = Vector2.ONE * d / 256.0
	return s


## Rodape com desenhos dos botoes do controle: [["dpad", "Escolher"], ["ok", "Jogar"], ["menu", ...], ["back", ...]]
static func hints(list: Array, y: float) -> Node2D:
	const ShapeK = preload("res://shape.gd")
	var root := Node2D.new()
	var x := 0.0
	for h in list:
		var id: String = h[0]
		if id == "dpad":
			root.add_child(icon("dpad", Vector2(x + 20, y + 20), 48))
		else:
			var s := ShapeK.new()
			s.position = Vector2(x + 20, y + 20)
			s.painter = func(c: CanvasItem) -> void:
				c.draw_circle(Vector2.ZERO, 20.0, Color(0.25, 0.70, 0.36) if id == "ok" else Color(0.23, 0.20, 0.36))
				c.draw_arc(Vector2.ZERO, 19.0, 0, TAU, 32, Color.WHITE, 3.0, true)
				if id == "menu":
					for k in 3:
						c.draw_line(Vector2(-9, -7 + k * 7), Vector2(9, -7 + k * 7), Color.WHITE, 3.0)
				elif id == "back":
					c.draw_arc(Vector2(1, 1), 8.0, -PI / 2.0, PI / 2.0, 14, Color.WHITE, 3.5, true)
					c.draw_line(Vector2(-6, -7), Vector2(1, -7), Color.WHITE, 3.5)
					c.draw_line(Vector2(-6, 9), Vector2(1, 9), Color.WHITE, 3.5)
					c.draw_colored_polygon(PackedVector2Array([Vector2(-12, -7), Vector2(-4, -14), Vector2(-4, 0)]), Color.WHITE)
			root.add_child(s)
			if id == "ok":
				root.add_child(label("OK", 18, Color.WHITE, Vector2(x, y + 7), Vector2(40, 26)))
		var l := label(h[1], 24, Color.WHITE, Vector2(x + 48, y + 2), Vector2(10, 36), HORIZONTAL_ALIGNMENT_LEFT)
		root.add_child(l)
		x += 48.0 + l.get_theme_default_font().get_string_size(h[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 40.0
	root.position.x = (1280.0 - (x - 40.0)) / 2.0
	return root
