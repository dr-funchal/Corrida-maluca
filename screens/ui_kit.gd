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
