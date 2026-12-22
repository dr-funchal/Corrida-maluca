extends RefCounted
## Toda a arte do jogo e desenhada por codigo (sem arquivos de imagem).
## Cada funcao recebe um CanvasItem 'c' e desenha na origem (0,0).
## Objetos que ficam no chao tem a origem no ponto de contato com o chao.

const W := 1280.0

const DINO := Color(0.36, 0.78, 0.40)
const DINO_D := Color(0.24, 0.60, 0.31)
const DINO_L := Color(0.88, 0.97, 0.64)
const CAT := Color(1.0, 0.62, 0.20)
const CAT_D := Color(0.85, 0.42, 0.10)
const CAT_L := Color(1.0, 0.95, 0.88)
const INK := Color(0.10, 0.10, 0.20)


# ---------------------------------------------------------------- utilitarios

static func ell(c: CanvasItem, ctr: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0) -> void:
	var pts := PackedVector2Array()
	var n := 26
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(Vector2(cos(a) * rx, sin(a) * ry).rotated(rot) + ctr)
	c.draw_colored_polygon(pts, col)


static func tri(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, col: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([a, b, d]), col)


static func eye(c: CanvasItem, p: Vector2, r: float, look: Vector2 = Vector2(2, 0)) -> void:
	c.draw_circle(p, r, Color.WHITE)
	c.draw_circle(p + look, r * 0.52, INK)
	c.draw_circle(p + look + Vector2(r * 0.2, -r * 0.22), r * 0.2, Color.WHITE)


static func hill_y(x: float, base: float, a1: float, k1: int, p1: float, a2: float, k2: int, p2: float) -> float:
	return base - a1 * (0.5 + 0.5 * sin(TAU * float(k1) * x / W + p1)) - a2 * (0.5 + 0.5 * sin(TAU * float(k2) * x / W + p2))


static func hills(c: CanvasItem, base: float, a1: float, k1: int, p1: float, a2: float, k2: int, p2: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var x := 0.0
	while x <= W + 0.5:
		pts.append(Vector2(x, hill_y(x, base, a1, k1, p1, a2, k2, p2)))
		x += 32.0
	pts.append(Vector2(W + 1.0, 730.0))
	pts.append(Vector2(0.0, 730.0))
	c.draw_colored_polygon(pts, col)


# ------------------------------------------------------------------- cenario

const Biomes = preload("res://data/biomes.gd")
const Pictures = preload("res://pictures.gd")   # obstaculos do 4o mundo

static var pal: Dictionary = Biomes.LIST[0]


static func set_biome(i: int) -> void:
	pal = Biomes.LIST[i % Biomes.LIST.size()]


static func sky(c: CanvasItem) -> void:
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 720), Vector2(0, 720)])
	var top: Color = pal["sky_top"]
	var bot: Color = pal["sky_bot"]
	c.draw_polygon(pts, PackedColorArray([top, top, bot, bot]))


static func stars(c: CanvasItem) -> void:
	var seed_v := 7919
	for i in 80:
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var x := float(seed_v % 1280)
		seed_v = (seed_v * 1103515245 + 12345) & 0x7fffffff
		var y := float(seed_v % 430)
		var r := 1.2 + float(i % 4) * 0.7
		c.draw_circle(Vector2(x, y), r, Color(1, 1, 0.92, 0.9))
		if i % 9 == 0:
			c.draw_line(Vector2(x - r * 3.0, y), Vector2(x + r * 3.0, y), Color(1, 1, 0.92, 0.6), 1.5)
			c.draw_line(Vector2(x, y - r * 3.0), Vector2(x, y + r * 3.0), Color(1, 1, 0.92, 0.6), 1.5)


static func sun(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 120.0, Color(1.0, 0.95, 0.5, 0.14))
	c.draw_circle(Vector2.ZERO, 92.0, Color(1.0, 0.93, 0.45, 0.22))
	c.draw_circle(Vector2.ZERO, 64.0, Color(1.0, 0.86, 0.28))
	c.draw_circle(Vector2.ZERO, 52.0, Color(1.0, 0.94, 0.55))


static func sun_rays(c: CanvasItem) -> void:
	for i in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector2(cos(a), sin(a))
		var n := Vector2(-d.y, d.x)
		tri(c, d * 74.0 + n * 7.0, d * 74.0 - n * 7.0, d * 108.0, Color(1.0, 0.9, 0.4, 0.8))


static func moon(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 96.0, Color(0.85, 0.9, 1.0, 0.12))
	c.draw_circle(Vector2.ZERO, 70.0, Color(0.85, 0.9, 1.0, 0.18))
	c.draw_circle(Vector2.ZERO, 48.0, Color(0.96, 0.96, 0.88))
	c.draw_circle(Vector2(-14, -10), 9.0, Color(0.85, 0.85, 0.76))
	c.draw_circle(Vector2(14, 12), 12.0, Color(0.87, 0.87, 0.78))
	c.draw_circle(Vector2(10, -20), 5.0, Color(0.85, 0.85, 0.76))
	c.draw_circle(Vector2(-20, 16), 6.0, Color(0.86, 0.86, 0.77))


static func far_hills(c: CanvasItem) -> void:
	hills(c, 470.0, 150.0, 2, 0.5, 70.0, 5, 1.7, pal["far"])


static func mid_hills(c: CanvasItem) -> void:
	var col: Color = pal["mid"]
	hills(c, 566.0, 92.0, 3, 2.0, 40.0, 7, 0.4, col)
	var kind: int = pal["tree"]
	var tc: Color = pal["tree_col"]
	var n := 0
	for x in [140.0, 470.0, 760.0, 1100.0]:
		n += 1
		var y := hill_y(x, 566.0, 92.0, 3, 2.0, 40.0, 7, 0.4) + 6.0
		if kind == 0:
			c.draw_rect(Rect2(x - 6.0, y - 40.0, 12.0, 44.0), Color(0.55, 0.38, 0.24))
			ell(c, Vector2(x, y - 62.0), 30.0, 28.0, tc)
			ell(c, Vector2(x - 17.0, y - 46.0), 21.0, 19.0, tc)
			ell(c, Vector2(x + 17.0, y - 46.0), 21.0, 19.0, tc)
			ell(c, Vector2(x - 6.0, y - 70.0), 14.0, 11.0, Color(0.42, 0.78, 0.40))
		elif kind == 1:  # palmeira
			c.draw_line(Vector2(x, y + 4.0), Vector2(x + 8.0, y - 70.0), Color(0.55, 0.38, 0.22), 9.0)
			for k in 5:
				var a := -PI / 2.0 + (float(k) - 2.0) * 0.7
				var tip := Vector2(x + 8.0, y - 72.0) + Vector2(cos(a), sin(a) + 0.35) * 52.0
				c.draw_line(Vector2(x + 8.0, y - 72.0), tip, tc, 7.0)
			c.draw_circle(Vector2(x + 6.0, y - 66.0), 5.0, Color(0.5, 0.3, 0.15))
		elif kind == 2:  # pinheiro com neve
			c.draw_rect(Rect2(x - 5.0, y - 18.0, 10.0, 22.0), Color(0.5, 0.35, 0.22))
			tri(c, Vector2(x - 30, y - 14), Vector2(x, y - 62), Vector2(x + 30, y - 14), tc)
			tri(c, Vector2(x - 24, y - 44), Vector2(x, y - 88), Vector2(x + 24, y - 44), tc)
			tri(c, Vector2(x - 12, y - 66), Vector2(x, y - 88), Vector2(x + 12, y - 66), Color(1, 1, 1))
			tri(c, Vector2(x - 20, y - 30), Vector2(x - 4, y - 50), Vector2(x + 6, y - 30), Color(1, 1, 1, 0.85))
		elif kind == 3:  # arvore de pirulito
			c.draw_rect(Rect2(x - 4.0, y - 52.0, 8.0, 56.0), Color(1, 0.95, 0.95))
			c.draw_circle(Vector2(x, y - 72.0), 30.0, tc)
			c.draw_circle(Vector2(x, y - 72.0), 22.0, Color(1, 1, 1))
			c.draw_circle(Vector2(x, y - 72.0), 14.0, tc)
			c.draw_circle(Vector2(x, y - 72.0), 6.0, Color(1, 1, 1))
		else:  # cristais
			for k in 3:
				var off := (float(k) - 1.0) * 18.0
				var hh := 50.0 - absf(off) * 0.9
				c.draw_colored_polygon(PackedVector2Array([Vector2(x + off, y + 4), Vector2(x + off - 10, y - hh * 0.6), Vector2(x + off, y - hh), Vector2(x + off + 10, y - hh * 0.6)]), tc)
				tri(c, Vector2(x + off, y - hh), Vector2(x + off + 10, y - hh * 0.6), Vector2(x + off + 2, y - hh * 0.2), Color(1, 1, 1, 0.4))


static func cloud(c: CanvasItem) -> void:
	var col := Color(1, 1, 1, 0.95)
	ell(c, Vector2(0, 0), 62.0, 26.0, col)
	ell(c, Vector2(-36, 6), 38.0, 21.0, col)
	ell(c, Vector2(38, 8), 42.0, 21.0, col)
	ell(c, Vector2(8, -16), 36.0, 26.0, col)
	ell(c, Vector2(0, 14), 70.0, 10.0, Color(0.85, 0.93, 1.0, 0.7))


static func ground(c: CanvasItem) -> void:
	var top: Color = pal["g_top"]
	var hi: Color = pal["g_hi"]
	var dirt: Color = pal["g_dirt"]
	var dark: Color = pal["g_dark"]
	var tuft: Color = pal["tuft"]
	var decor: int = pal["decor"]
	c.draw_rect(Rect2(0, 0, W + 2.0, 300), dirt)
	c.draw_rect(Rect2(0, 24, W + 2.0, 6), dark)
	c.draw_rect(Rect2(0, -8, W + 2.0, 32), top)
	c.draw_rect(Rect2(0, -8, W + 2.0, 9), hi)
	var x := 24.0
	while x < W - 10.0:
		if decor == 0 or decor == 3:
			tri(c, Vector2(x - 9, -8), Vector2(x - 1, -26), Vector2(x + 7, -8), tuft)
			tri(c, Vector2(x + 1, -8), Vector2(x + 10, -22), Vector2(x + 17, -8), tuft.darkened(0.06))
		elif decor >= 5:
			break
		elif decor == 2:
			ell(c, Vector2(x, -10), 16.0, 7.0, Color(1, 1, 1))
		else:
			ell(c, Vector2(x, 2), 14.0, 4.0, tuft)
		x += 64.0
	for i in 18:
		ell(c, Vector2(i * 71 + 30, 62 + (i * 37) % 120), 10 + (i % 3) * 4, 6 + (i % 2) * 2, dark)
	if decor == 0:
		var fl := [Color(1, 0.45, 0.6), Color(1, 0.85, 0.3), Color(0.7, 0.55, 1.0), Color(1, 1, 1)]
		for i in 9:
			var fx := 70.0 + float(i) * 140.0
			c.draw_line(Vector2(fx, 4), Vector2(fx, 12), Color(0.2, 0.55, 0.2), 3.0)
			c.draw_circle(Vector2(fx, 2), 6.0, fl[i % 4])
			c.draw_circle(Vector2(fx, 2), 2.5, Color(1, 0.95, 0.5))
	elif decor == 3:
		var sp := [Color(1, 1, 1), Color(0.6, 0.9, 1.0), Color(1, 0.9, 0.3), Color(0.7, 1.0, 0.6)]
		for i in 26:
			var sx := 20.0 + float(i) * 49.0
			c.draw_line(Vector2(sx, 4.0 + float(i % 3) * 5.0), Vector2(sx + 9.0, 8.0 + float(i % 3) * 5.0), sp[i % 4], 4.0)
	elif decor == 2:
		for i in 14:
			c.draw_circle(Vector2(30.0 + float(i) * 91.0, 8.0 + float(i % 3) * 4.0), 2.5, Color(0.8, 0.92, 1.0))
	elif decor == 4:
		for i in 6:
			var cx := 100.0 + float(i) * 210.0
			ell(c, Vector2(cx, 6), 30.0, 6.0, dark)


static func shadow(c: CanvasItem) -> void:
	ell(c, Vector2.ZERO, 50.0, 9.0, Color(0, 0, 0, 0.22))


# ----------------------------------------------------------------- obstaculos

static func rock(c: CanvasItem, col: Color = Color(0.55, 0.58, 0.67), hi: Color = Color(0.69, 0.72, 0.80)) -> void:
	ell(c, Vector2(0, 0), 48.0, 9.0, Color(0, 0, 0, 0.2))
	ell(c, Vector2(0, -30), 41.0, 32.0, col)
	ell(c, Vector2(-9, -42), 22.0, 12.0, hi, -0.3)
	eye(c, Vector2(-13, -34), 9.0)
	eye(c, Vector2(13, -34), 9.0)
	c.draw_arc(Vector2(0, -16), 9.0, 0.3, PI - 0.3, 10, INK, 3.0)


static func mushroom(c: CanvasItem) -> void:
	ell(c, Vector2(0, 0), 40.0, 8.0, Color(0, 0, 0, 0.2))
	ell(c, Vector2(0, -20), 15.0, 22.0, Color(1.0, 0.95, 0.85))
	ell(c, Vector2(0, -50), 39.0, 25.0, Color(0.92, 0.20, 0.22))
	c.draw_rect(Rect2(-40, -50, 80, 8), Color(1.0, 0.95, 0.85, 0.0))
	for p in [Vector2(-18, -58), Vector2(10, -66), Vector2(24, -48), Vector2(-4, -46)]:
		c.draw_circle(p, 6.0, Color(1, 1, 1))
	eye(c, Vector2(-6, -24), 5.5)
	eye(c, Vector2(7, -24), 5.5)
	c.draw_arc(Vector2(0, -14), 5.0, 0.3, PI - 0.3, 8, INK, 2.5)


static func snowman(c: CanvasItem) -> void:
	var w := Color(0.97, 0.99, 1.0)
	var sh := Color(0.80, 0.88, 0.97)
	ell(c, Vector2(0, 0), 42.0, 8.0, Color(0, 0, 0, 0.18))
	ell(c, Vector2(0, -24), 31.0, 25.0, w)
	ell(c, Vector2(0, -62), 24.0, 21.0, w)
	ell(c, Vector2(0, -92), 19.0, 17.0, w)
	ell(c, Vector2(8, -22), 18.0, 16.0, sh)
	c.draw_rect(Rect2(-20, -80, 40, 7), Color(0.9, 0.2, 0.25))
	c.draw_rect(Rect2(8, -80, 8, 22), Color(0.9, 0.2, 0.25))
	c.draw_rect(Rect2(-13, -112, 26, 14), Color(0.2, 0.2, 0.3))
	c.draw_rect(Rect2(-19, -100, 38, 5), Color(0.2, 0.2, 0.3))
	eye(c, Vector2(-7, -95), 5.0)
	eye(c, Vector2(7, -95), 5.0)
	tri(c, Vector2(0, -90), Vector2(0, -85), Vector2(18, -86), Color(1.0, 0.55, 0.1))
	c.draw_line(Vector2(-22, -66), Vector2(-48, -80), Color(0.4, 0.28, 0.18), 3.5)
	c.draw_line(Vector2(22, -66), Vector2(48, -80), Color(0.4, 0.28, 0.18), 3.5)
	for y in [-30.0, -18.0]:
		c.draw_circle(Vector2(0, y), 3.0, INK)


static func lollipop(c: CanvasItem) -> void:
	ell(c, Vector2(0, 0), 28.0, 7.0, Color(0, 0, 0, 0.18))
	c.draw_rect(Rect2(-4, -72, 8, 72), Color(1, 0.95, 0.95))
	c.draw_line(Vector2(-4, -60), Vector2(4, -52), Color(1, 0.5, 0.7), 3.0)
	c.draw_line(Vector2(-4, -40), Vector2(4, -32), Color(1, 0.5, 0.7), 3.0)
	c.draw_line(Vector2(-4, -20), Vector2(4, -12), Color(1, 0.5, 0.7), 3.0)
	c.draw_circle(Vector2(0, -88), 26.0, Color(1.0, 0.35, 0.60))
	c.draw_circle(Vector2(0, -88), 20.0, Color(1, 1, 1))
	c.draw_circle(Vector2(0, -88), 14.0, Color(0.45, 0.80, 1.0))
	c.draw_circle(Vector2(0, -88), 7.0, Color(1, 1, 1))
	eye(c, Vector2(-8, -90), 5.5)
	eye(c, Vector2(8, -90), 5.5)
	c.draw_arc(Vector2(0, -80), 6.0, 0.3, PI - 0.3, 8, INK, 2.5)


static func cupcake(c: CanvasItem) -> void:
	ell(c, Vector2(0, 0), 42.0, 8.0, Color(0, 0, 0, 0.18))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-26, 0), Vector2(26, 0), Vector2(32, -30), Vector2(-32, -30)]), Color(0.96, 0.76, 0.42))
	for x in [-18.0, -6.0, 6.0, 18.0]:
		c.draw_line(Vector2(x, -2), Vector2(x * 1.2, -28), Color(0.85, 0.6, 0.28), 3.0)
	ell(c, Vector2(0, -38), 35.0, 15.0, Color(1.0, 0.55, 0.78))
	ell(c, Vector2(0, -50), 26.0, 13.0, Color(1.0, 0.68, 0.86))
	ell(c, Vector2(0, -60), 14.0, 9.0, Color(1.0, 0.8, 0.92))
	c.draw_circle(Vector2(0, -70), 7.0, Color(0.9, 0.1, 0.2))
	eye(c, Vector2(-10, -42), 6.0)
	eye(c, Vector2(10, -42), 6.0)
	c.draw_arc(Vector2(0, -34), 6.0, 0.3, PI - 0.3, 8, INK, 2.5)


static func alien(c: CanvasItem) -> void:
	var g := Color(0.50, 0.90, 0.40)
	ell(c, Vector2(0, 0), 40.0, 8.0, Color(0, 0, 0, 0.2))
	ell(c, Vector2(-14, -4), 12.0, 7.0, g.darkened(0.2))
	ell(c, Vector2(14, -4), 12.0, 7.0, g.darkened(0.2))
	c.draw_line(Vector2(-12, -56), Vector2(-18, -74), g.darkened(0.2), 3.0)
	c.draw_line(Vector2(12, -56), Vector2(18, -74), g.darkened(0.2), 3.0)
	c.draw_circle(Vector2(-18, -76), 5.0, Color(1.0, 0.4, 0.7))
	c.draw_circle(Vector2(18, -76), 5.0, Color(1.0, 0.4, 0.7))
	ell(c, Vector2(0, -30), 31.0, 29.0, g)
	ell(c, Vector2(8, -22), 18.0, 16.0, g.lightened(0.15))
	eye(c, Vector2(0, -36), 15.0, Vector2(0, 0))
	c.draw_arc(Vector2(0, -16), 9.0, 0.3, PI - 0.3, 10, INK, 3.0)


static func crystal(c: CanvasItem) -> void:
	var col := Color(0.35, 0.88, 1.0)
	ell(c, Vector2(0, 0), 38.0, 7.0, Color(0, 0, 0, 0.2))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-30, 0), Vector2(-26, -44), Vector2(-14, -56), Vector2(-8, 0)]), col.darkened(0.15))
	c.draw_colored_polygon(PackedVector2Array([Vector2(8, 0), Vector2(14, -50), Vector2(26, -40), Vector2(32, 0)]), col.darkened(0.15))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-18, 0), Vector2(-16, -70), Vector2(0, -96), Vector2(16, -70), Vector2(18, 0)]), col)
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -96), Vector2(16, -70), Vector2(18, 0), Vector2(4, 0)]), col.lightened(0.25))
	tri(c, Vector2(-12, -64), Vector2(-4, -86), Vector2(-4, -50), Color(1, 1, 1, 0.45))
	eye(c, Vector2(-5, -44), 5.5)
	eye(c, Vector2(7, -44), 5.5)
	c.draw_arc(Vector2(1, -32), 5.0, 0.3, PI - 0.3, 8, INK, 2.5)


## Desenha um obstaculo de chao pelo id (ver data/obstacles.gd).
static func obstacle(c: CanvasItem, kind: String) -> void:
	if Pictures.has(kind):
		Pictures.obstacle(c, kind)
		return
	match kind:
		"rock_sand":
			rock(c, Color(0.88, 0.72, 0.46), Color(0.97, 0.84, 0.60))
		"rock_ice":
			rock(c, Color(0.62, 0.82, 0.95), Color(0.85, 0.95, 1.0))
		"rock_moon":
			rock(c, Color(0.50, 0.50, 0.58), Color(0.68, 0.68, 0.76))
		"cactus":
			cactus(c)
		"log":
			log_(c)
		"mushroom":
			mushroom(c)
		"snowman":
			snowman(c)
		"lollipop":
			lollipop(c)
		"cupcake":
			cupcake(c)
		"alien":
			alien(c)
		"crystal":
			crystal(c)
		"hole":
			hole(c)
		"ice":
			ice(c)
		"jelly":
			jelly(c)
		"meteor":
			meteor(c)
		"boulder":
			boulder(c)
		_:
			rock(c)


# ------------------------------------------------------------- passaros
# todos voam para a esquerda; origem no centro do corpo

static func bird(c: CanvasItem, body: Color, belly: Color, sc: float = 1.0) -> void:
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(sc, sc))
	tri(c, Vector2(20, -2), Vector2(46, -14), Vector2(46, 8), body.darkened(0.2))
	ell(c, Vector2(0, 0), 29.0, 20.0, body)
	ell(c, Vector2(2, 7), 19.0, 10.0, belly)
	c.draw_circle(Vector2(-24, -8), 15.0, body)
	tri(c, Vector2(-30, -20), Vector2(-24, -34), Vector2(-18, -20), body.darkened(0.15))
	tri(c, Vector2(-36, -10), Vector2(-52, -4), Vector2(-36, 0), Color(1.0, 0.62, 0.12))
	eye(c, Vector2(-26, -11), 6.5, Vector2(-1, 0))
	c.draw_circle(Vector2(-20, -2), 4.0, Color(1, 0.55, 0.6, 0.5))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func bird_wing(c: CanvasItem, col: Color, sc: float = 1.0) -> void:
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(sc, sc))
	ell(c, Vector2(4, -16), 13.0, 22.0, col, 0.35)
	ell(c, Vector2(14, -14), 10.0, 17.0, col.lightened(0.15), 0.7)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ----------------------------------------------------------- escudo / bolha

static func shield(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 96.0, Color(0.45, 0.8, 1.0, 0.16))
	c.draw_arc(Vector2.ZERO, 96.0, 0.0, TAU, 48, Color(0.65, 0.92, 1.0, 0.9), 5.0)
	c.draw_arc(Vector2.ZERO, 82.0, 3.6, 4.7, 12, Color(1, 1, 1, 0.7), 6.0)


static func shield_item(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 30.0, Color(0.45, 0.8, 1.0, 0.35))
	c.draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 32, Color(0.7, 0.95, 1.0), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-13, -14), Vector2(13, -14), Vector2(13, 2), Vector2(0, 16), Vector2(-13, 2)]), Color(0.25, 0.55, 1.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -10), Vector2(3, -3), Vector2(10, -3), Vector2(4, 2), Vector2(6, 9), Vector2(0, 5), Vector2(-6, 9), Vector2(-4, 2), Vector2(-10, -3), Vector2(-3, -3)]), Color(1, 0.95, 0.4))
	c.draw_arc(Vector2.ZERO, 22.0, 3.7, 4.6, 8, Color(1, 1, 1, 0.8), 4.0)


static func cactus(c: CanvasItem) -> void:
	var g := Color(0.30, 0.70, 0.36)
	var gd := Color(0.22, 0.56, 0.28)
	ell(c, Vector2(0, 0), 36.0, 8.0, Color(0, 0, 0, 0.2))
	ell(c, Vector2(-28, -62), 10.0, 24.0, g)
	ell(c, Vector2(-18, -40), 16.0, 9.0, g)
	ell(c, Vector2(28, -72), 10.0, 22.0, g)
	ell(c, Vector2(18, -52), 16.0, 9.0, g)
	ell(c, Vector2(0, -48), 21.0, 48.0, g)
	ell(c, Vector2(8, -48), 9.0, 42.0, gd)
	eye(c, Vector2(-8, -62), 7.0)
	eye(c, Vector2(8, -62), 7.0)
	c.draw_arc(Vector2(0, -48), 8.0, 0.3, PI - 0.3, 10, INK, 3.0)
	for p in [Vector2(-12, -30), Vector2(12, -26), Vector2(-4, -88)]:
		c.draw_line(p, p + Vector2(0, -7), Color(1, 1, 0.8), 2.0)
	c.draw_circle(Vector2(0, -96), 8.0, Color(1.0, 0.45, 0.65))
	c.draw_circle(Vector2(0, -96), 3.0, Color(1.0, 0.9, 0.4))


static func log_(c: CanvasItem) -> void:
	var bark := Color(0.60, 0.40, 0.24)
	ell(c, Vector2(0, 0), 70.0, 9.0, Color(0, 0, 0, 0.2))
	c.draw_rect(Rect2(-58, -52, 114, 52), bark)
	ell(c, Vector2(-58, -26), 13.0, 26.0, Color(0.50, 0.33, 0.19))
	c.draw_rect(Rect2(-56, -46, 108, 5), Color(0.50, 0.33, 0.19))
	c.draw_rect(Rect2(-56, -30, 108, 5), Color(0.50, 0.33, 0.19))
	c.draw_rect(Rect2(-56, -14, 108, 5), Color(0.50, 0.33, 0.19))
	ell(c, Vector2(56, -26), 14.0, 26.0, Color(0.88, 0.68, 0.42))
	ell(c, Vector2(56, -26), 9.5, 18.0, Color(0.74, 0.54, 0.32))
	ell(c, Vector2(56, -26), 4.5, 9.0, Color(0.88, 0.68, 0.42))
	tri(c, Vector2(-30, -52), Vector2(-20, -70), Vector2(-12, -52), Color(0.40, 0.78, 0.34))
	tri(c, Vector2(-22, -52), Vector2(-4, -64), Vector2(-4, -52), Color(0.30, 0.66, 0.30))


static func bee(c: CanvasItem) -> void:
	# a abelha voa para a esquerda, entao o rosto fica a esquerda
	ell(c, Vector2(0, 0), 34.0, 24.0, Color(1.0, 0.84, 0.15))
	ell(c, Vector2(2, 0), 5.0, 22.0, Color(0.25, 0.18, 0.12))
	ell(c, Vector2(16, 0), 5.0, 20.0, Color(0.25, 0.18, 0.12))
	tri(c, Vector2(32, -5), Vector2(32, 5), Vector2(46, 0), Color(0.25, 0.18, 0.12))
	eye(c, Vector2(-18, -6), 9.0, Vector2(-2, 1))
	c.draw_arc(Vector2(-20, 6), 6.0, 0.3, PI - 0.3, 8, INK, 2.5)
	c.draw_line(Vector2(-22, -18), Vector2(-28, -30), INK, 2.5)
	c.draw_circle(Vector2(-28, -31), 3.5, INK)


static func bee_wing(c: CanvasItem) -> void:
	ell(c, Vector2(0, -16), 15.0, 22.0, Color(0.75, 0.92, 1.0, 0.85), 0.35)
	ell(c, Vector2(12, -14), 12.0, 18.0, Color(0.75, 0.92, 1.0, 0.7), 0.7)


# -------------------------------------------------------------------- itens

static func apple(c: CanvasItem) -> void:
	c.draw_circle(Vector2(-7, 2), 17.0, Color(0.92, 0.16, 0.20))
	c.draw_circle(Vector2(7, 2), 17.0, Color(0.92, 0.16, 0.20))
	c.draw_circle(Vector2(0, 6), 17.0, Color(0.92, 0.16, 0.20))
	c.draw_circle(Vector2(-8, -3), 5.0, Color(1, 0.7, 0.7, 0.8))
	c.draw_line(Vector2(0, -10), Vector2(2, -22), Color(0.4, 0.26, 0.14), 3.5)
	tri(c, Vector2(2, -17), Vector2(18, -26), Vector2(12, -12), Color(0.35, 0.78, 0.3))


static func heart(c: CanvasItem) -> void:
	var col := Color(1.0, 0.27, 0.45)
	c.draw_circle(Vector2(-12, -6), 14.0, col)
	c.draw_circle(Vector2(12, -6), 14.0, col)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-25, -1), Vector2(25, -1), Vector2(0, 28)]), col)
	c.draw_circle(Vector2(-14, -10), 5.0, Color(1, 0.8, 0.85, 0.85))


static func star(c: CanvasItem) -> void:
	var out := PackedVector2Array()
	var inn := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		var r := 36.0 if i % 2 == 0 else 16.0
		out.append(Vector2(cos(a), sin(a)) * r)
		var r2 := 28.0 if i % 2 == 0 else 12.0
		inn.append(Vector2(cos(a), sin(a)) * r2)
	c.draw_colored_polygon(out, Color(1.0, 0.65, 0.1))
	c.draw_colored_polygon(inn, Color(1.0, 0.9, 0.2))
	eye(c, Vector2(-7, -2), 4.5, Vector2(0, 0))
	eye(c, Vector2(7, -2), 4.5, Vector2(0, 0))
	c.draw_arc(Vector2(0, 5), 5.0, 0.3, PI - 0.3, 8, INK, 2.0)


static func aura(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 96.0, Color(1.0, 0.9, 0.3, 0.14))
	c.draw_circle(Vector2.ZERO, 78.0, Color(1.0, 0.92, 0.4, 0.2))
	c.draw_circle(Vector2.ZERO, 60.0, Color(1.0, 0.95, 0.6, 0.22))


static func dot(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 8.0, Color.WHITE)


# ------------------------------------------------------------------- herois
# Os herois olham para a direita; a origem fica nos pes.

static func leg(c: CanvasItem, col: Color, foot: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-8, -4), Vector2(8, -4), Vector2(7, 26), Vector2(-7, 26)]), col)
	ell(c, Vector2(5, 28), 15.0, 8.0, foot)


static func dino_leg_back(c: CanvasItem) -> void:
	leg(c, DINO_D, DINO_D)


static func dino_leg_front(c: CanvasItem) -> void:
	leg(c, DINO, DINO)


static func dino_tail(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(8, -15), Vector2(-60, 10), Vector2(8, 17)]), DINO)
	tri(c, Vector2(-8, -8), Vector2(-60, 10), Vector2(-8, 12), DINO_D)


static func dino_body(c: CanvasItem) -> void:
	for p in [Vector2(-26, -88), Vector2(-7, -95), Vector2(13, -93)]:
		tri(c, p + Vector2(-10, 8), p + Vector2(0, -18), p + Vector2(10, 8), Color(1.0, 0.62, 0.2))
	ell(c, Vector2(0, -62), 40.0, 32.0, DINO)
	ell(c, Vector2(6, -54), 27.0, 21.0, DINO_L)
	ell(c, Vector2(24, -58), 9.0, 5.0, DINO_D, 0.6)
	ell(c, Vector2(32, -100), 33.0, 28.0, DINO)
	ell(c, Vector2(54, -94), 19.0, 14.0, DINO)
	ell(c, Vector2(52, -86), 16.0, 8.0, DINO_L)
	eye(c, Vector2(38, -110), 11.0, Vector2(3, 1))
	c.draw_circle(Vector2(64, -99), 2.5, DINO_D)
	c.draw_arc(Vector2(52, -93), 11.0, 0.35, 2.3, 12, Color(0.15, 0.22, 0.15), 3.0)
	c.draw_circle(Vector2(29, -92), 7.0, Color(1, 0.55, 0.6, 0.55))


static func cat_leg_back(c: CanvasItem) -> void:
	leg(c, CAT_D, CAT_L)


static func cat_leg_front(c: CanvasItem) -> void:
	leg(c, CAT, CAT_L)


static func cat_tail(c: CanvasItem) -> void:
	var pts := PackedVector2Array([Vector2(4, 0), Vector2(-24, -6), Vector2(-40, -28), Vector2(-34, -52)])
	c.draw_polyline(pts, CAT, 13.0)
	c.draw_circle(Vector2(4, 0), 6.5, CAT)
	c.draw_circle(Vector2(-34, -52), 8.0, CAT_L)


static func cat_body(c: CanvasItem) -> void:
	ell(c, Vector2(0, -58), 38.0, 30.0, CAT)
	ell(c, Vector2(7, -51), 24.0, 19.0, CAT_L)
	for x in [-24.0, -10.0, 4.0]:
		c.draw_line(Vector2(x, -86.0), Vector2(x + 3.0, -72.0), CAT_D, 6.0)
	# orelhas
	tri(c, Vector2(8, -112), Vector2(10, -148), Vector2(34, -122), CAT)
	tri(c, Vector2(13, -118), Vector2(15, -138), Vector2(28, -123), Color(1.0, 0.7, 0.75))
	tri(c, Vector2(30, -122), Vector2(54, -148), Vector2(58, -108), CAT)
	tri(c, Vector2(36, -122), Vector2(52, -138), Vector2(53, -115), Color(1.0, 0.7, 0.75))
	# cabeca
	ell(c, Vector2(33, -94), 36.0, 30.0, CAT)
	ell(c, Vector2(38, -82), 19.0, 12.0, CAT_L)
	for x in [24.0, 34.0]:
		c.draw_line(Vector2(x, -122.0), Vector2(x - 2.0, -112.0), CAT_D, 4.0)
	eye(c, Vector2(22, -100), 10.5, Vector2(3, 1))
	eye(c, Vector2(47, -100), 10.5, Vector2(3, 1))
	tri(c, Vector2(31, -90), Vector2(43, -90), Vector2(37, -83), Color(1.0, 0.5, 0.6))
	c.draw_arc(Vector2(33, -80), 5.5, 0.2, PI - 0.2, 8, INK, 2.5)
	c.draw_arc(Vector2(43, -80), 5.5, 0.2, PI - 0.2, 8, INK, 2.5)
	c.draw_line(Vector2(54, -86), Vector2(76, -92), INK, 2.0)
	c.draw_line(Vector2(54, -81), Vector2(76, -79), INK, 2.0)
	c.draw_line(Vector2(14, -86), Vector2(-6, -92), INK, 2.0)
	c.draw_line(Vector2(14, -81), Vector2(-6, -79), INK, 2.0)
	c.draw_circle(Vector2(14, -86), 6.0, Color(1, 0.5, 0.55, 0.45))


# ------------------------------------------------------------ fantasias
# Origem no ponto de encaixe: topo da cabeca (head), rosto (face) ou ombros (back).

static func costume(c: CanvasItem, id: String) -> void:
	match id:
		"crown":
			var gold := Color(1.0, 0.82, 0.2)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-30, 6), Vector2(-30, -22), Vector2(-16, -8), Vector2(0, -30), Vector2(16, -8), Vector2(30, -22), Vector2(30, 6)]), gold)
			c.draw_rect(Rect2(-30, -2, 60, 9), Color(0.9, 0.62, 0.1))
			c.draw_circle(Vector2(0, -22), 4.5, Color(0.9, 0.2, 0.3))
			c.draw_circle(Vector2(-22, -14), 3.5, Color(0.3, 0.6, 1.0))
			c.draw_circle(Vector2(22, -14), 3.5, Color(0.3, 0.8, 0.4))
		"party":
			c.draw_colored_polygon(PackedVector2Array([Vector2(-22, 8), Vector2(22, 8), Vector2(2, -66)]), Color(0.98, 0.35, 0.65))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-14, -18), Vector2(14, -18), Vector2(10, -32), Vector2(-8, -32)]), Color(1.0, 0.9, 0.3))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-20, 6), Vector2(20, 6), Vector2(17, -6), Vector2(-17, -6)]), Color(0.35, 0.75, 1.0))
			c.draw_circle(Vector2(2, -68), 8.0, Color(1.0, 0.95, 0.5))
		"wizard":
			var pur := Color(0.45, 0.30, 0.85)
			ell(c, Vector2(0, 6), 46.0, 9.0, pur.darkened(0.15))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-28, 4), Vector2(28, 4), Vector2(14, -50), Vector2(10, -86), Vector2(-6, -60)]), pur)
			c.draw_rect(Rect2(-28, -6, 56, 9), Color(1.0, 0.82, 0.2))
			for p in [Vector2(-8, -24), Vector2(10, -42), Vector2(4, -62)]:
				c.draw_circle(p, 3.5, Color(1.0, 0.95, 0.5))
		"glasses":
			var dark := Color(0.08, 0.08, 0.14)
			ell(c, Vector2(-14, 0), 16.0, 11.0, dark)
			ell(c, Vector2(14, 0), 16.0, 11.0, dark)
			c.draw_line(Vector2(-3, -2), Vector2(3, -2), dark, 4.0)
			c.draw_line(Vector2(-28, -2), Vector2(-46, -6), dark, 4.0)
			ell(c, Vector2(-18, -4), 6.0, 3.0, Color(1, 1, 1, 0.5), -0.4)
			ell(c, Vector2(10, -4), 6.0, 3.0, Color(1, 1, 1, 0.5), -0.4)
		"cape":
			var red := Color(0.88, 0.12, 0.22)
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -6), Vector2(4, 22), Vector2(-24, 70), Vector2(-62, 78), Vector2(-52, 36), Vector2(-30, 6)]), red)
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -6), Vector2(4, 22), Vector2(-24, 70), Vector2(-30, 40)]), red.darkened(0.2))
			c.draw_circle(Vector2(2, -2), 5.0, Color(1.0, 0.82, 0.2))


# ------------------------------------------------------------ companheiro (Toto)

static func pet_dog(c: CanvasItem) -> void:
	var fur := Color(0.92, 0.66, 0.30)
	var light := Color(1.0, 0.92, 0.78)
	ell(c, Vector2(0, 0), 36.0, 6.0, Color(0, 0, 0, 0.18))
	ell(c, Vector2(0, -34), 34.0, 22.0, fur)
	ell(c, Vector2(8, -28), 20.0, 14.0, light)
	c.draw_circle(Vector2(30, -52), 20.0, fur)
	ell(c, Vector2(44, -48), 12.0, 9.0, light)
	c.draw_circle(Vector2(52, -52), 4.0, INK)
	ell(c, Vector2(18, -66), 9.0, 15.0, fur.darkened(0.25), 0.4)
	ell(c, Vector2(40, -68), 8.0, 13.0, fur.darkened(0.25), -0.3)
	eye(c, Vector2(34, -57), 6.0, Vector2(1, 0))
	c.draw_arc(Vector2(46, -44), 6.0, 0.2, PI - 0.2, 8, INK, 2.0)
	ell(c, Vector2(48, -41), 5.0, 3.0, Color(1.0, 0.5, 0.55))
	c.draw_rect(Rect2(14, -42, 14, 7), Color(0.9, 0.2, 0.25))
	for lx in [-16.0, 16.0]:
		ell(c, Vector2(lx, -8), 7.0, 11.0, fur)
		ell(c, Vector2(lx + 3, -1), 9.0, 4.0, light)


static func pet_tail(c: CanvasItem) -> void:
	c.draw_polyline(PackedVector2Array([Vector2(0, 0), Vector2(-14, -10), Vector2(-20, -28)]), Color(0.92, 0.66, 0.30), 9.0)
	c.draw_circle(Vector2(-20, -28), 5.0, Color(1.0, 0.92, 0.78))


# ------------------------------------------------------------ icones das figurinhas
# Desenhados em 0,0 com ~44 de raio.

static func sticker_icon(c: CanvasItem, icon: String) -> void:
	match icon:
		"star":
			star(c)
		"apple":
			apple(c)
		"shield":
			shield_item(c)
		"sun":
			c.draw_circle(Vector2.ZERO, 22.0, Color(1.0, 0.85, 0.3))
			for i in 8:
				var a := TAU * float(i) / 8.0
				c.draw_line(Vector2(cos(a), sin(a)) * 28.0, Vector2(cos(a), sin(a)) * 40.0, Color(1.0, 0.75, 0.2), 5.0)
		"snow":
			for i in 3:
				var a := PI * float(i) / 3.0
				c.draw_line(Vector2(cos(a), sin(a)) * 38.0, Vector2(cos(a), sin(a)) * -38.0, Color(0.6, 0.85, 1.0), 6.0)
			c.draw_circle(Vector2.ZERO, 8.0, Color(0.85, 0.95, 1.0))
		"candy":
			c.draw_circle(Vector2(0, -8), 28.0, Color(1.0, 0.35, 0.6))
			c.draw_circle(Vector2(0, -8), 20.0, Color.WHITE)
			c.draw_circle(Vector2(0, -8), 12.0, Color(0.45, 0.8, 1.0))
			c.draw_line(Vector2(0, 20), Vector2(0, 42), Color(1, 0.95, 0.95), 6.0)
		"rocket":
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -42), Vector2(14, -10), Vector2(14, 22), Vector2(-14, 22), Vector2(-14, -10)]), Color(0.9, 0.92, 1.0))
			tri(c, Vector2(-14, 8), Vector2(-28, 28), Vector2(-14, 22), Color(0.9, 0.25, 0.3))
			tri(c, Vector2(14, 8), Vector2(28, 28), Vector2(14, 22), Color(0.9, 0.25, 0.3))
			c.draw_circle(Vector2(0, -10), 7.0, Color(0.4, 0.8, 1.0))
			tri(c, Vector2(-8, 24), Vector2(8, 24), Vector2(0, 42), Color(1.0, 0.7, 0.2))
		"trophy":
			c.draw_colored_polygon(PackedVector2Array([Vector2(-22, -30), Vector2(22, -30), Vector2(16, 6), Vector2(-16, 6)]), Color(1.0, 0.82, 0.2))
			c.draw_rect(Rect2(-5, 6, 10, 16), Color(0.9, 0.7, 0.15))
			c.draw_rect(Rect2(-18, 22, 36, 8), Color(0.85, 0.6, 0.12))
			c.draw_arc(Vector2(-22, -16), 10.0, PI / 2.0, PI * 1.5, 8, Color(1.0, 0.82, 0.2), 4.0)
			c.draw_arc(Vector2(22, -16), 10.0, -PI / 2.0, PI / 2.0, 8, Color(1.0, 0.82, 0.2), 4.0)
		"flame":
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -40), Vector2(22, -4), Vector2(18, 24), Vector2(0, 36), Vector2(-18, 24), Vector2(-22, -4), Vector2(-8, -14)]), Color(1.0, 0.5, 0.15))
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -14), Vector2(12, 10), Vector2(0, 28), Vector2(-12, 10)]), Color(1.0, 0.9, 0.3))
		"bolt":
			c.draw_colored_polygon(PackedVector2Array([Vector2(6, -42), Vector2(-20, 4), Vector2(-2, 4), Vector2(-8, 42), Vector2(22, -8), Vector2(2, -8)]), Color(1.0, 0.88, 0.2))
		"flag":
			c.draw_line(Vector2(-18, -40), Vector2(-18, 42), Color(0.7, 0.7, 0.8), 5.0)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-16, -38), Vector2(26, -26), Vector2(-16, -12)]), Color(0.3, 0.75, 0.45))
		"crown":
			costume(c, "crown")
			c.scale = Vector2.ONE
		"calendar":
			c.draw_rect(Rect2(-30, -26, 60, 56), Color.WHITE)
			c.draw_rect(Rect2(-30, -26, 60, 16), Color(0.9, 0.3, 0.35))
			c.draw_circle(Vector2(0, 10), 10.0, Color(0.3, 0.75, 0.45))
		"paw":
			c.draw_circle(Vector2(0, 14), 17.0, Color(0.55, 0.65, 0.95))
			for p in [Vector2(-22, -6), Vector2(-8, -22), Vector2(8, -22), Vector2(22, -6)]:
				c.draw_circle(p, 8.0, Color(0.55, 0.65, 0.95))
		"medal":
			c.draw_colored_polygon(PackedVector2Array([Vector2(-16, -42), Vector2(-4, -42), Vector2(6, -10), Vector2(-6, -10)]), Color(0.9, 0.3, 0.35))
			c.draw_colored_polygon(PackedVector2Array([Vector2(16, -42), Vector2(4, -42), Vector2(-6, -10), Vector2(6, -10)]), Color(0.3, 0.5, 0.95))
			c.draw_circle(Vector2(0, 14), 22.0, Color(1.0, 0.82, 0.2))
			c.draw_circle(Vector2(0, 14), 14.0, Color(1.0, 0.92, 0.5))
		"hat":
			costume(c, "party")
		_:
			c.draw_circle(Vector2.ZERO, 26.0, Color(0.6, 0.6, 0.8))


# ------------------------------------------------------------ chefes
# Origem no chao (centro dos pes), olham para a esquerda (para o heroi). Altura ~ 230.

static func boss(c: CanvasItem, biome: int) -> void:
	ell(c, Vector2(0, 0), 120.0, 14.0, Color(0, 0, 0, 0.2))
	match biome:
		0:  # Pedrao, golem de pedra com musgo
			var rock := Color(0.55, 0.58, 0.67)
			ell(c, Vector2(-112, -96), 30.0, 56.0, rock.darkened(0.1), 0.3)
			ell(c, Vector2(112, -96), 30.0, 56.0, rock.darkened(0.1), -0.3)
			ell(c, Vector2(0, -110), 104.0, 112.0, rock)
			ell(c, Vector2(-24, -150), 56.0, 30.0, rock.lightened(0.15), -0.3)
			for p in [Vector2(-50, -216), Vector2(0, -222), Vector2(48, -214)]:
				ell(c, p, 26.0, 15.0, Color(0.35, 0.72, 0.35))
			eye(c, Vector2(-34, -124), 24.0, Vector2(-3, 1))
			eye(c, Vector2(34, -124), 24.0, Vector2(-3, 1))
			c.draw_arc(Vector2(0, -92), 34.0, 0.2, PI - 0.2, 14, INK, 7.0)
			c.draw_rect(Rect2(-14, -68, 12, 14), Color.WHITE)
			c.draw_rect(Rect2(6, -68, 12, 14), Color.WHITE)
		1:  # Escorpiao
			var body := Color(0.92, 0.5, 0.2)
			for k in 4:
				c.draw_line(Vector2(-60.0 + float(k) * 36.0, -34), Vector2(-76.0 + float(k) * 36.0, 0), body.darkened(0.3), 8.0)
			ell(c, Vector2(0, -64), 112.0, 52.0, body)
			ell(c, Vector2(-10, -80), 70.0, 24.0, body.lightened(0.2))
			c.draw_polyline(PackedVector2Array([Vector2(60, -80), Vector2(110, -120), Vector2(112, -176), Vector2(74, -206)]), body, 20.0)
			tri(c, Vector2(62, -206), Vector2(92, -216), Vector2(76, -176), Color(1.0, 0.85, 0.3))
			for sgn in [-1.0, 1.0]:
				var py: float = -84.0 if sgn < 0.0 else -50.0
				c.draw_line(Vector2(-90, py), Vector2(-150, py - 30.0), body.darkened(0.1), 14.0)
				ell(c, Vector2(-158, py - 34.0), 30.0, 22.0, body.darkened(0.15), 0.5)
			eye(c, Vector2(-60, -92), 20.0, Vector2(-3, 1))
			eye(c, Vector2(-22, -96), 20.0, Vector2(-3, 1))
			c.draw_arc(Vector2(-40, -62), 18.0, 0.2, PI - 0.2, 10, INK, 5.0)
		2:  # Yeti
			var fur := Color(0.92, 0.96, 1.0)
			ell(c, Vector2(-100, -96), 28.0, 58.0, fur.darkened(0.08), 0.3)
			ell(c, Vector2(100, -96), 28.0, 58.0, fur.darkened(0.08), -0.3)
			ell(c, Vector2(-44, -10), 44.0, 20.0, fur.darkened(0.05))
			ell(c, Vector2(44, -10), 44.0, 20.0, fur.darkened(0.05))
			ell(c, Vector2(0, -110), 100.0, 108.0, fur)
			ell(c, Vector2(0, -126), 62.0, 54.0, Color(0.7, 0.85, 1.0))
			eye(c, Vector2(-26, -136), 20.0, Vector2(-2, 1))
			eye(c, Vector2(26, -136), 20.0, Vector2(-2, 1))
			c.draw_arc(Vector2(0, -108), 28.0, 0.2, PI - 0.2, 12, INK, 6.0)
			ell(c, Vector2(0, -90), 12.0, 8.0, Color(1.0, 0.5, 0.55))
			tri(c, Vector2(-50, -206), Vector2(-30, -240), Vector2(-14, -204), fur)
			tri(c, Vector2(50, -206), Vector2(30, -240), Vector2(14, -204), fur)
		3:  # Rei Cupcake
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2.9, 2.9))
			cupcake(c)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			costume(c, "crown")
		_:  # OVNI maluco
			ell(c, Vector2(0, -150), 74.0, 66.0, Color(0.6, 0.9, 1.0, 0.85))
			c.draw_set_transform(Vector2(0, -106), 0.0, Vector2(1.7, 1.7))
			alien(c)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			ell(c, Vector2(0, -92), 138.0, 38.0, Color(0.62, 0.64, 0.78))
			ell(c, Vector2(0, -102), 110.0, 22.0, Color(0.78, 0.8, 0.92))
			var cols := [Color(1, 0.4, 0.5), Color(1, 0.9, 0.3), Color(0.4, 1, 0.6), Color(0.4, 0.8, 1), Color(0.9, 0.5, 1)]
			for k in 5:
				c.draw_circle(Vector2(-90.0 + float(k) * 45.0, -90.0), 8.0, cols[k])
			c.draw_colored_polygon(PackedVector2Array([Vector2(-50, -60), Vector2(50, -60), Vector2(90, 0), Vector2(-90, 0)]), Color(1.0, 0.95, 0.5, 0.18))


# ------------------------------------------------ perigos e itens novos

## Meteoro: origem no centro (cai do ceu e depois rola).
static func meteor(c: CanvasItem) -> void:
	c.draw_circle(Vector2(26, -16), 34.0, Color(1.0, 0.6, 0.2, 0.25))
	tri(c, Vector2(20, -30), Vector2(70, -62), Vector2(34, -4), Color(1.0, 0.55, 0.15, 0.7))
	tri(c, Vector2(24, -4), Vector2(78, -4), Vector2(30, 24), Color(1.0, 0.8, 0.3, 0.55))
	ell(c, Vector2.ZERO, 34.0, 30.0, Color(0.42, 0.30, 0.34))
	ell(c, Vector2(-9, -9), 18.0, 11.0, Color(0.62, 0.46, 0.48), -0.4)
	c.draw_circle(Vector2(10, 8), 7.0, Color(0.28, 0.2, 0.24))
	eye(c, Vector2(-10, -2), 8.0, Vector2(-2, 1))
	eye(c, Vector2(10, -2), 8.0, Vector2(-2, 1))
	c.draw_arc(Vector2(0, 14), 8.0, 0.3, PI - 0.3, 8, INK, 3.0)


## Pedregulho lancado pelo chefao (origem no centro).
static func boulder(c: CanvasItem) -> void:
	ell(c, Vector2.ZERO, 36.0, 34.0, Color(0.5, 0.48, 0.55))
	ell(c, Vector2(-10, -12), 20.0, 12.0, Color(0.68, 0.66, 0.74), -0.4)
	c.draw_line(Vector2(6, -22), Vector2(12, -4), Color(0.28, 0.26, 0.32), 3.0)
	c.draw_line(Vector2(12, -4), Vector2(4, 8), Color(0.28, 0.26, 0.32), 3.0)
	eye(c, Vector2(-10, 0), 8.0, Vector2(-2, 1))
	eye(c, Vector2(8, 0), 8.0, Vector2(-2, 1))
	c.draw_line(Vector2(-12, 16), Vector2(12, 16), INK, 3.0)


static func pet_item(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 34.0, Color(1.0, 0.7, 0.8, 0.35))
	c.draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.9), 4.0)
	c.draw_circle(Vector2(0, 4), 19.0, Color(0.92, 0.66, 0.30))
	ell(c, Vector2(-16, -10), 8.0, 15.0, Color(0.7, 0.45, 0.2), 0.3)
	ell(c, Vector2(16, -10), 8.0, 15.0, Color(0.7, 0.45, 0.2), -0.3)
	ell(c, Vector2(0, 12), 11.0, 8.0, Color(1.0, 0.92, 0.78))
	c.draw_circle(Vector2(0, 8), 3.5, INK)
	eye(c, Vector2(-8, 0), 5.0, Vector2(0, 0))
	eye(c, Vector2(8, 0), 5.0, Vector2(0, 0))


static func mount_item(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 36.0, Color(1.0, 0.9, 0.4, 0.35))
	c.draw_arc(Vector2.ZERO, 36.0, 0.0, TAU, 32, Color(1.0, 0.92, 0.55), 4.0)
	c.draw_circle(Vector2(0, 4), 20.0, Color(0.88, 0.9, 0.97))
	ell(c, Vector2(-15, -14), 8.0, 9.0, Color(0.88, 0.9, 0.97))
	ell(c, Vector2(15, -14), 8.0, 9.0, Color(0.88, 0.9, 0.97))
	for p in [Vector2(-9, -2), Vector2(10, -4), Vector2(2, 14)]:
		c.draw_circle(p, 3.0, Color(0.4, 0.42, 0.6))
	eye(c, Vector2(-8, 2), 5.5, Vector2(0, 0))
	eye(c, Vector2(8, 2), 5.5, Vector2(0, 0))
	c.draw_circle(Vector2(0, 11), 3.0, Color(1.0, 0.55, 0.6))
	tri(c, Vector2(-8, -20), Vector2(0, -32), Vector2(8, -20), Color(1.0, 0.85, 0.2))


## Estrela de ataque: pegar machuca o chefao.
static func attack_star(c: CanvasItem) -> void:
	c.draw_circle(Vector2.ZERO, 58.0, Color(1.0, 0.9, 0.3, 0.2))
	c.draw_circle(Vector2.ZERO, 46.0, Color(1.0, 0.9, 0.3, 0.26))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.45, 1.45))
	star(c)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------ aventura: novidades de cada cenario

## Buraco no chao (Campo). Origem no nivel do chao, no centro.
static func hole(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-66, -9, 132, 134), Color(0.16, 0.09, 0.08))
	c.draw_rect(Rect2(-66, 60, 132, 65), Color(0.09, 0.05, 0.06))
	for s in [-1.0, 1.0]:
		c.draw_colored_polygon(PackedVector2Array([Vector2(66.0 * s, -9), Vector2(52.0 * s, 20), Vector2(60.0 * s, 60), Vector2(50.0 * s, 125), Vector2(66.0 * s, 125)]), Color(0.40, 0.26, 0.17))
		ell(c, Vector2(64.0 * s, -8), 15.0, 7.0, Color(0.52, 0.86, 0.38))
	# placa de aviso
	c.draw_line(Vector2(-88, 0), Vector2(-88, -44), Color(0.5, 0.33, 0.2), 6.0)
	tri(c, Vector2(-112, -40), Vector2(-64, -40), Vector2(-88, -84), Color(1.0, 0.82, 0.2))
	c.draw_line(Vector2(-88, -70), Vector2(-88, -54), INK, 5.0)
	c.draw_circle(Vector2(-88, -46), 3.0, INK)


## Pista de gelo (Neve): largura total 480.
static func ice(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-240, -10, 480, 22), Color(0.55, 0.85, 1.0))
	ell(c, Vector2(-240, 1), 16.0, 11.0, Color(0.55, 0.85, 1.0))
	ell(c, Vector2(240, 1), 16.0, 11.0, Color(0.55, 0.85, 1.0))
	c.draw_rect(Rect2(-236, -9, 472, 6), Color(0.88, 0.98, 1.0))
	for i in 7:
		var x := -200.0 + float(i) * 64.0
		c.draw_line(Vector2(x, 7), Vector2(x + 26.0, -3), Color(1, 1, 1, 0.8), 4.0)


## Gelatina que faz pular (Doces).
static func jelly(c: CanvasItem) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-52, 0), Vector2(-44, -34), Vector2(44, -34), Vector2(52, 0)]), Color(0.35, 0.85, 0.45, 0.95))
	ell(c, Vector2(0, -34), 44.0, 12.0, Color(0.60, 0.97, 0.62))
	ell(c, Vector2(-16, -38), 14.0, 4.0, Color(1, 1, 1, 0.75))
	eye(c, Vector2(-14, -16), 7.0, Vector2(0, -2))
	eye(c, Vector2(14, -16), 7.0, Vector2(0, -2))
	c.draw_arc(Vector2(0, -10), 6.0, 0.3, PI - 0.3, 8, INK, 2.5)
	tri(c, Vector2(-16, -62), Vector2(16, -62), Vector2(0, -84), Color(1.0, 0.9, 0.3))


## Balde de agua (desafio do dragao).
static func bucket(c: CanvasItem) -> void:
	c.draw_circle(Vector2(0, 0), 50.0, Color(0.5, 0.85, 1.0, 0.30))
	c.draw_arc(Vector2(0, -16), 25.0, PI, TAU, 16, Color(0.85, 0.88, 0.95), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-28, -16), Vector2(28, -16), Vector2(20, 28), Vector2(-20, 28)]), Color(0.25, 0.45, 0.92))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-26, -4), Vector2(26, -4), Vector2(25, 5), Vector2(-25, 5)]), Color(1.0, 0.85, 0.3))
	ell(c, Vector2(0, -16), 28.0, 9.0, Color(0.62, 0.92, 1.0))
	drop(c, Vector2(-20, -38), 0.8)
	drop(c, Vector2(18, -40), 1.0)


static func drop(c: CanvasItem, p: Vector2, s: float = 1.0) -> void:
	c.draw_circle(p, 8.0 * s, Color(0.35, 0.72, 1.0))
	tri(c, p + Vector2(-7, -3) * s, p + Vector2(7, -3) * s, p + Vector2(0, -18) * s, Color(0.35, 0.72, 1.0))


## Linha de chegada: arco com bandeira quadriculada. Origem no chao, no centro.
static func finish(c: CanvasItem) -> void:
	for x in [-70.0, 70.0]:
		c.draw_rect(Rect2(x - 8.0, -330, 16, 330), Color(0.95, 0.95, 1.0))
		for k in 6:
			c.draw_rect(Rect2(x - 8.0, -330.0 + float(k) * 55.0, 16, 27), Color(0.92, 0.28, 0.34))
	for r in 3:
		for k in 8:
			c.draw_rect(Rect2(-84.0 + float(k) * 21.0, -352.0 + float(r) * 21.0, 21, 21), Color.WHITE if (r + k) % 2 == 0 else INK)
	for k in 7:
		c.draw_rect(Rect2(-70.0 + float(k) * 20.0, -8.0, 20, 10), Color.WHITE if k % 2 == 0 else INK)
		c.draw_rect(Rect2(-70.0 + float(k) * 20.0, 2.0, 20, 10), INK if k % 2 == 0 else Color.WHITE)


## Riscos de vento da tempestade de areia (faixa de 1280 que se repete).
static func sand_wind(c: CanvasItem) -> void:
	for i in 40:
		var x := fmod(float(i) * 211.0, W)
		var y := 40.0 + fmod(float(i) * 97.0, 540.0)
		c.draw_line(Vector2(x, y), Vector2(x + 60.0 + float(i % 4) * 22.0, y + 5.0), Color(1.0, 0.92, 0.7, 0.55), 3.0 + float(i % 3))


## Veu de areia: mais forte na direita, de onde vem os obstaculos.
static func sand_veil(c: CanvasItem) -> void:
	var a := Color(0.92, 0.72, 0.40, 0.10)
	var b := Color(0.88, 0.66, 0.34, 0.80)
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 720), Vector2(0, 720)]), PackedColorArray([a, b, b, a]))
