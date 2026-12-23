extends Node2D
## Descida maluca: ladeira vista de tras, em tres pistas (duas para os menores). Setas trocam de pista, OK/cima pula.
## O chao e um shader de perspectiva num retangulo so (leve para o Fire TV); o resto sao imagens que crescem.
## Bater diminui a velocidade e desfaz o combo; o main cobra macas e vida (sinal bumped), como na corrida.

signal finished(clean: bool)
signal apple(mult: int)
signal bumped

const ShapeS = preload("res://shape.gd")
const Art = preload("res://art.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const Avatars = preload("res://game/avatars.gd")
const Modes = preload("res://data/modes.gd")

const W := 1280.0
const HOR := 300.0         # linha do horizonte
const GH := 420.0          # altura do chao na tela
const ME := 1.42           # distancia do heroi (1 = borda de baixo da tela)
const FAR := 15.0
const LANE := 345.0
const HALF := 560.0        # meia largura da pista

## encaixe do heroi no assento: [escala do assento, altura do heroi, corte]
## corte: nas pecas de uma imagem so, a parte de baixo (a partir desta fracao) volta por cima do heroi
const SEAT := {"tras_treno": [0.92, 98.0], "tras_boia": [1.18, 56.0], "tras_nuvem": [1.06, 36.0],
	"p_dragaobarco": [1.65, 70.0, 0.66], "p_bandeja": [1.6, 62.0, 0.66],
	"p_barco": [1.5, 72.0, 0.66], "p_tartaruga": [1.5, 48.0, 0.62], "p_carrinho": [1.45, 128.0, 0.34],
	"p_prancha": [1.65, 66.0, 0.68], "p_disco": [1.6, 66.0, 0.55],
	"p_metro": [1.5, 82.0, 0.62], "p_patinete": [1.05, 30.0, 0.7], "p_rolima": [1.45, 74.0, 0.55], "p_bateau": [1.6, 100.0, 0.56], "p_lambreta": [1.15, 74.0, 0.45]}
const THEMES := {
	"rio": {"name": "Descida do Rio!", "biome": 6, "back": "amazonia_longe", "ride": "tras_boia", "side": "lado_rio", "kind": 0,
		"sky": [Color("36b3c9"), Color("e2fbd2")], "track": Color("2aa5d8"), "line": Color("8fe6ff"), "out": Color("7fd062"), "dark": Color("4fae4c"), "edge": Color("f3dca0"),
		"obs": ["croc", "frog", "d_tora", "d_pedra"]},
	"neve": {"name": "Descida na Neve!", "biome": 11, "back": "inverno_longe", "ride": "tras_treno", "side": "lado_neve", "kind": 1,
		"sky": [Color("12205e"), Color("b48ae0")], "track": Color("dcecff"), "line": Color("a9c8f4"), "out": Color("eef4ff"), "dark": Color("b4c8f0"), "edge": Color("8fc4f7"),
		"obs": ["ourico", "d_boneco", "pinguins", "d_gelo"]},
	"ceu": {"name": "Descida do Arco-íris!", "biome": 8, "back": "reino_longe", "ride": "tras_nuvem", "side": "lado_ceu", "kind": 2,
		"sky": [Color("3f74ec"), Color("ffd9f2")], "track": Color("ffffff"), "line": Color("ffffff"), "out": Color("ffffff"), "dark": Color("c3c6f5"), "edge": Color("ffd766"),
		"obs": ["teacup", "pumpkin", "hat", "raio"]},
	"china": {"name": "Descida do Dragão!", "biome": 7, "back": "china_longe", "ride": "p_dragaobarco", "side": "p_pagode", "kind": 0,
		"sky": [Color("4fa3e0"), Color("ffe9c0")], "track": Color("2f9fb0"), "line": Color("9ce8e0"), "out": Color("8fc468"), "dark": Color("5f9e4c"), "edge": Color("d9534a"),
		"sides": [["p_pagode", "p_lotus"], ["p_porcelana", "p_lotus", "p_tambor"], ["p_pagode", "p_tambor", "p_porcelana"]],
		"obs": ["p_carpa", "p_porcelana", "p_tambor", "p_lotus"]},
	"restaurante": {"name": "Descida da Calda!", "biome": 5, "back": "restaurante_longe", "ride": "p_bandeja", "side": "p_panquecas", "kind": 0,
		"sky": [Color("4aa8f0"), Color("fff3d6")], "track": Color("8a4a24"), "line": Color("c98a4c"), "out": Color("ffd9a0"), "dark": Color("f2b76a"), "edge": Color("fff6e8"),
		"sides": [["p_panquecas", "p_milkshake"], ["p_hamburguer", "p_ketchup", "p_milkshake"], ["p_panquecas", "p_hamburguer", "p_ketchup"]],
		"obs": ["p_hamburguer", "p_milkshake", "p_almondega", "p_ketchup"]},
	"pirata": {"name": "Descida da Cachoeira!", "biome": 13, "back": "piratas_ladeira", "ride": "p_barco", "side": "bautesouro", "kind": 0,
		"sky": [Color("3fa9f0"), Color("dff6ff")], "track": Color("22a0cc"), "line": Color("8fe6ff"), "out": Color("f2d08a"), "dark": Color("d9b060"), "edge": Color("ffffff"),
		"sides": [["barril", "carangueijo", "p_rocha", "p_toco", "papagaio_voa"], ["p_barco", "ancora", "balas", "barril", "papagaio_voa"], ["p_barco", "bautesouro", "p_barril", "balas", "carangueijo"]],
		"gate": "p_barco",
		"later": [
			{"sky": [Color("2f8fd8"), Color("fff0c8")], "out": Color("f4c878"), "dark": Color("d29a50"), "tint": Color("ffffff"), "back": "piratas_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("d99a70"), "dark": Color("a86a58"), "tint": Color("ffc0a0"), "back": "piratas_ladeira"}],
		"obs": ["p_rocha", "p_barril", "p_redemoinho", "p_toco"]},
	"mar": {"name": "Passeio da Tartaruga!", "biome": 14, "back": "mar_ladeira", "ride": "p_tartaruga", "side": "coral", "kind": 0, "spray": Color("dff8ff"),
		"sky": [Color("0b6fb8"), Color("7fe0f0")], "track": Color("1c86b8"), "line": Color("7fdcf0"), "out": Color("e8d6a0"), "dark": Color("b89a68"), "edge": Color("f6e8c0"),
		"sides": [["coral", "ostra", "ourico_mar", "p_coral"], ["aguaviva", "baiacu", "p_concha", "ancora", "p_coral"], ["coral", "eremita", "ostra", "bautesouro", "aguaviva"]],
		"gate": "p_coral",
		"later": [
			{"sky": [Color("07508f"), Color("48c0d8")], "out": Color("c8d0a0"), "dark": Color("8a9a70"), "tint": Color("c0f0e0"), "back": "mar_ladeira2"},
			{"sky": [Color("1a1c5e"), Color("3a78b8")], "out": Color("8a80b8"), "dark": Color("5a5488"), "tint": Color("a8a0f0"), "back": "mar_ladeira"}],
		"obs": ["p_coral", "p_ancora", "p_medusa", "p_concha"]},
	"mina": {"name": "O Carrinho da Mina!", "biome": 16, "back": "templo_ladeira", "ride": "p_carrinho", "side": "tocha", "kind": 1, "spray": Color("ffcf7a"),
		"tint": Color(0.34, 0.27, 0.36), "sky": [Color("120a18"), Color("3a2430")], "track": Color("8a6a48"), "line": Color("4a3626"), "out": Color("4a3a40"), "dark": Color("2e2228"), "edge": Color("c99a4a"),
		"sides": [["tocha", "coluna", "vaso_antigo", "coluna"], ["tocha", "p_estalagmite", "p_minerio", "morcego_voa"], ["tocha", "bautesouro", "pedrarolante", "coluna", "vaso_antigo"]],
		"gate": "coluna",
		"later": [
			{"sky": [Color("1a0a08"), Color("6a2a18")], "out": Color("5a342a"), "dark": Color("381c18"), "tint": Color(0.55, 0.28, 0.20), "back": "templo_ladeira2"},
			{"sky": [Color("08121f"), Color("1a4a6a")], "out": Color("2c3c58"), "dark": Color("182438"), "tint": Color(0.20, 0.36, 0.55), "back": "templo_ladeira"}],
		"obs": ["p_minerio", "p_viga", "p_quebrado", "p_estalagmite"]},
	"metro": {"name": "Descida no Metrô!", "biome": 17, "back": "centro_ladeira", "ride": "p_metro", "side": "poste_sp", "kind": 1,
		"sky": [Color("3f9ae0"), Color("dff0ff")], "track": Color("6a6e7a"), "line": Color("b8bcc8"), "out": Color("d8a8a0"), "dark": Color("a87870"), "edge": Color("ffd766"),
		"sides": [["poste_sp", "palmeira_sp"], ["placa_metro", "banca", "pombo"], ["poste_sp", "pipoca", "palmeira_sp", "placa_metro"]],
		"gate": "poste_sp",
		"later": [{"sky": [Color("3f9ae0"), Color("fff0c8")], "out": Color("d8a8a0"), "dark": Color("a87870"), "tint": Color("ffffff"), "back": "centro_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("b08890"), "dark": Color("806070"), "tint": Color("ffc8b0"), "back": "centro_ladeira"}],
		"obs": ["hidrante", "banca", "pipoca", "cone"]},
	"patinete": {"name": "Descida da Paulista!", "biome": 18, "back": "paulista_ladeira", "ride": "p_patinete", "side": "arvore_sp", "kind": 1,
		"sky": [Color("3f9ae0"), Color("dff0ff")], "track": Color("6a6e78"), "line": Color("c8ccd4"), "out": Color("a8c890"), "dark": Color("80a068"), "edge": Color("ffffff"),
		"sides": [["arvore_sp", "predio_sp"], ["ponto_onibus", "arvore_sp", "drone"], ["predio_sp", "ponto_onibus", "arvore_sp"]],
		"gate": "arvore_sp",
		"later": [{"sky": [Color("3f9ae0"), Color("fff0c8")], "out": Color("a8c890"), "dark": Color("80a068"), "tint": Color("ffffff"), "back": "paulista_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("b08890"), "dark": Color("806070"), "tint": Color("ffc8b0"), "back": "paulista_ladeira"}],
		"obs": ["cone", "motoboy", "onibus", "hidrante"]},
	"rolima": {"name": "Ladeira do Pelourinho!", "biome": 19, "back": "salvador_ladeira", "ride": "p_rolima", "side": "casarao", "kind": 1,
		"sky": [Color("2f9ae8"), Color("d0f4ff")], "track": Color("b89878"), "line": Color("8a6a4c"), "out": Color("90d070"), "dark": Color("60a850"), "edge": Color("ffd766"),
		"sides": [["casarao", "coqueiro"], ["fitinhas", "casarao", "gaivota"], ["coqueiro", "fitinhas", "casarao"]],
		"gate": "fitinhas",
		"later": [{"sky": [Color("2f9ae8"), Color("fff0c8")], "out": Color("90d070"), "dark": Color("60a850"), "tint": Color("ffffff"), "back": "salvador_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("b08890"), "dark": Color("806070"), "tint": Color("ffc8b0"), "back": "salvador_ladeira"}],
		"obs": ["tambor", "acaraje", "coco", "tonel"]},
	"sena": {"name": "Passeio no Rio Sena!", "biome": 20, "back": "paris_ladeira", "ride": "p_bateau", "side": "poste_paris", "kind": 0,
		"sky": [Color("5aa0e0"), Color("f4ecff")], "track": Color("3a90b8"), "line": Color("a8dcf0"), "out": Color("b8d8a0"), "dark": Color("88b070"), "edge": Color("f0e8d8"),
		"sides": [["poste_paris", "flores"], ["ponte", "poste_paris", "balao_paris"], ["flores", "ponte", "poste_paris"]],
		"gate": "poste_paris",
		"later": [{"sky": [Color("5aa0e0"), Color("fff0c8")], "out": Color("b8d8a0"), "dark": Color("88b070"), "tint": Color("ffffff"), "back": "paris_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("b08890"), "dark": Color("806070"), "tint": Color("ffc8b0"), "back": "paris_ladeira"}],
		"obs": ["tonel", "baguetes", "mesinha", "p_toco"]},
	"lambreta": {"name": "De Lambreta por Roma!", "biome": 21, "back": "roma_ladeira", "ride": "p_lambreta", "side": "cipreste", "kind": 1,
		"sky": [Color("48a0e0"), Color("fff0d0")], "track": Color("9a8a78"), "line": Color("c8b8a0"), "out": Color("c8b878"), "dark": Color("a09058"), "edge": Color("f0e0c0"),
		"sides": [["cipreste", "coluna_roma"], ["estatua_roma", "cipreste", "andorinha"], ["coluna_roma", "estatua_roma", "cipreste"]],
		"gate": "coluna_roma",
		"later": [{"sky": [Color("48a0e0"), Color("fff0c8")], "out": Color("c8b878"), "dark": Color("a09058"), "tint": Color("ffffff"), "back": "roma_ladeira2"},
			{"sky": [Color("3a3f8f"), Color("ff9f6a")], "out": Color("b08890"), "dark": Color("806070"), "tint": Color("ffc8b0"), "back": "roma_ladeira"}],
		"obs": ["anfora", "coluna_caida", "pizza_carro", "tonel"]},
	"deserto": {"name": "Descida nas Dunas!", "biome": 1, "back": "deserto_longe", "ride": "p_prancha", "side": "p_palmeira", "kind": 1, "spray": Color("ffe2a0"),
		"sky": [Color("3fa9f0"), Color("ffe7b0")], "track": Color("f2c46a"), "line": Color("d89a45"), "out": Color("f7d98e"), "dark": Color("e6b45c"), "edge": Color("c9772f"),
		"sides": [["p_palmeira", "p_cacto"], ["p_cacto", "p_vaso", "p_escorpiao"], ["p_palmeira", "p_vaso", "p_cacto"]],
		"obs": ["p_cacto", "p_escorpiao", "p_vaso", "p_novelo"]},
	"espaco": {"name": "Descida Espacial!", "biome": 4, "back": "espaco_longe", "ride": "p_disco", "side": "p_planeta", "kind": 1, "spray": Color("9ff3ff"),
		"sky": [Color("070726"), Color("2d1c62")], "track": Color("5a47b8"), "line": Color("38e0ff"), "out": Color("b4a0dd"), "dark": Color("8670bd"), "edge": Color("38e0ff"),
		"sides": [["p_planeta", "p_asteroide"], ["p_satelite", "p_cometa", "p_asteroide"], ["p_planeta", "p_alien", "p_satelite"]],
		"obs": ["p_asteroide", "p_alien", "p_satelite", "p_cometa"]},
}
## altura de cada enfeite em relacao ao padrao, e quais flutuam
const SIDE_H := {"p_palmeira": 1.25, "barril": 0.55, "carangueijo": 0.42, "ancora": 0.75, "balas": 0.5, "p_rocha": 0.6, "papagaio_voa": 0.5,
	"bautesouro": 0.55, "p_barril": 0.55, "p_barco": 1.5, "coral": 0.9, "ostra": 0.55, "ourico_mar": 0.45, "aguaviva": 0.6, "baiacu": 0.5,
	"p_concha": 0.6, "eremita": 0.5, "coluna": 1.3, "vaso_antigo": 0.6, "p_estalagmite": 1.1, "p_minerio": 0.55, "morcego_voa": 0.45,
	"pedrarolante": 0.7, "p_lotus": 0.45, "p_porcelana": 0.6, "p_tambor": 0.6, "p_milkshake": 0.85, "p_hamburguer": 0.6, "p_ketchup": 0.75,
	"poste_sp": 1.3, "palmeira_sp": 1.3, "placa_metro": 0.9, "banca": 0.6, "pombo": 0.45, "pipoca": 0.65, "arvore_sp": 1.2, "predio_sp": 1.5,
	"ponto_onibus": 1.0, "drone": 0.5, "casarao": 1.4, "coqueiro": 1.35, "fitinhas": 1.0, "gaivota": 0.45, "poste_paris": 1.3, "flores": 0.75,
	"ponte": 0.8, "balao_paris": 0.6, "cipreste": 1.35, "coluna_roma": 1.2, "estatua_roma": 1.0, "andorinha": 0.45,
	"p_cacto": 0.8, "p_vaso": 0.55, "p_escorpiao": 0.45, "p_satelite": 0.6, "p_cometa": 0.55, "p_asteroide": 0.55, "p_alien": 0.6}
const FLOATS := ["pombo", "drone", "gaivota", "balao_paris", "andorinha", "papagaio_voa", "aguaviva", "baiacu", "morcego_voa", "p_satelite", "p_cometa", "p_alien"]
const SHADER := """shader_type canvas_item;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float scroll = 0.0;
uniform float bend = 0.0;
uniform float wave = 0.0;
uniform int kind = 0;
uniform float lanes = 3.0;
uniform vec4 track : source_color;
uniform vec4 line : source_color;
uniform vec4 outc : source_color;
uniform vec4 outd : source_color;
uniform vec4 edge : source_color;
vec3 rainbow(float u) { return clamp(abs(mod(u * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	float z = 1.0 / max(UV.y, 0.012);
	float q = 1.0 - 1.0 / z;
	float x = ((UV.x - 0.5) * 1280.0 - bend * q * q) * z;
	float v = z * 1.6 + scroll * 1.6;
	float ax = abs(x) / 560.0;
	float near = clamp(1.5 - z * 0.12, 0.0, 1.0);
	float px = z / 560.0 * 2.5;
	float big = texture(grain, vec2(x * 0.00042, v * 0.11)).r;
	float fine = texture(grain, vec2(x * 0.0021, v * 0.50 + (kind == 0 && ax < 1.0 ? wave : 0.0))).r;
	vec3 t;
	float rim = 0.0;
	if (kind == 0) {
		float u = big * 0.55 + fine * 0.45;
		t = mix(track.rgb, track.rgb * 0.80, smoothstep(0.45, 0.62, big));
		t = mix(t, line.rgb, smoothstep(0.54, 0.62, u) * 0.60);
		t = mix(t, vec3(1.0), smoothstep(0.62, 0.76, fine) * 0.75 * near);
		rim = smoothstep(0.80 + (fine - 0.5) * 0.25, 0.92, ax) * 0.75;
	} else if (kind == 1) {
		t = mix(track.rgb, line.rgb, smoothstep(0.42, 0.66, big) * 0.55);
		float lane = fract((x / 1120.0 + 0.5) * lanes);
		float rut = min(abs(lane - 0.36), abs(lane - 0.64));
		t = mix(t, line.rgb * 0.92, (1.0 - smoothstep(0.012, 0.035 + px, rut)) * 0.75 * near);
		t += smoothstep(0.60, 0.80, fine) * 0.08 * near;
	} else {
		t = mix(vec3(1.0), rainbow(0.02 + (x / 1120.0 + 0.5) * 0.80), 0.60);
		t += (fine - 0.5) * 0.14 * near + smoothstep(0.58, 0.80, fine) * 0.14 * near;
	}
	t = mix(t, vec3(1.0), rim);
	float ln = abs(fract((x / 1120.0 + 0.5) * lanes + 0.5) - 0.5) * 1120.0 / lanes;
	float dash = smoothstep(0.40, 0.46, abs(fract(v * 0.6) - 0.5) + 0.2);
	t = mix(t, vec3(1.0), (1.0 - smoothstep(6.0, 9.0 + z * 1.5, ln)) * dash * 0.50 * near * step(ax, 0.9));
	vec3 g = mix(outc.rgb, outd.rgb, smoothstep(0.36, 0.64, big * 0.6 + fine * 0.4));
	g += (fine - 0.5) * 0.16 * near;
	float lip = 1.0 + (fine - 0.5) * 0.05 * near;
	vec3 e = edge.rgb * (0.88 + 0.24 * fine);
	vec3 c = mix(t, e, smoothstep(0.94 * lip - px, 0.94 * lip + px, ax));
	c = mix(c, g * 0.80, smoothstep(1.06 * lip - px, 1.06 * lip + px, ax));
	c = mix(c, g, smoothstep(1.06, 1.22, ax));
	float haze = smoothstep(5.0, 45.0, z);
	COLOR = vec4(mix(c, mix(outc.rgb, vec3(1.0), 0.45), haze * 0.55), smoothstep(0.0, 0.03, UV.y));
}
"""

var active := false
var score := 0             # macas da descida
var hits := 0
var lane := 1
var _lanes: Array = []
var _sky: Polygon2D
var _back: Array = []
var _back2: Array = []    # o horizonte do proximo trecho, aparecendo aos poucos
var _stage := 0           # trecho da descida (0 a 2): muda enfeites, cores e horizonte
var _blend := 1.0         # 0..1 da passagem de um trecho para o outro
var _from: Dictionary = {}
var _last_side := ""
var _ground: ColorRect
var _mat: ShaderMaterial
var _root: Node2D
var _rider: Node2D
var _body: Sprite2D
var _hat: Sprite2D        # chapeu de explorador (carrinho da mina)
var _ride: Sprite2D
var _front: Sprite2D         # borda da frente do assento, por cima do heroi
var _spray: CPUParticles2D
var _blob: GradientTexture2D  # sombra macia, a mesma para tudo
var _shadow: Node2D
var _things: Array = []    # {n, x, z, kind, h, sc, done}
var _th: Dictionary = {}
var _t := 0.0
var _len := 32.0
var _v := 5.0
var _vmax := 6.5
var _ease := 1.0
var _hard := 1.0
var _scroll := 0.0
var _bend := 0.0
var _px := 0.0
var _h := 0.0
var _vh := 0.0
var _next := 0.0
var _side := 0.0
var _rows := 0
var _free := 1
var _combo := 0
var _safe := 0.0
var _st := ""
var _end_t := 0.0
var _title: Label
var _sub: Label
var _count: Label
var _bar: ColorRect
var _photo: Control
var _status: ShapeS           # coracoes e escudo, como na corrida
var _lives := 3
var _shield := false


func setup() -> void:
	_sky = Polygon2D.new()
	_sky.polygon = PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 340), Vector2(0, 340)])
	add_child(_sky)
	for i in 2:
		var s := Sprite2D.new()
		s.centered = false
		add_child(s)
		_back.append(s)
	for i in 2:
		var s := Sprite2D.new()
		s.centered = false
		add_child(s)
		_back2.append(s)
	_ground = ColorRect.new()
	_ground.position = Vector2(0, HOR)
	_ground.size = Vector2(W, GH)
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_ground.material = _mat
	var fn := FastNoiseLite.new()
	fn.frequency = 0.035
	fn.fractal_octaves = 3
	var gi := fn.get_seamless_image(128, 128)
	gi.generate_mipmaps()
	_mat.set_shader_parameter("grain", ImageTexture.create_from_image(gi))
	_blob = GradientTexture2D.new()
	_blob.width = 64
	_blob.height = 64
	_blob.fill = GradientTexture2D.FILL_RADIAL
	_blob.fill_from = Vector2(0.5, 0.5)
	_blob.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(0.02, 0.03, 0.15, 0.42))
	gr.set_color(1, Color(0.02, 0.03, 0.15, 0.0))
	gr.add_point(0.55, Color(0.02, 0.03, 0.15, 0.30))
	_blob.gradient = gr
	add_child(_ground)
	_root = Node2D.new()
	add_child(_root)
	_shadow = _shape(func(c: CanvasItem) -> void:
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.22))
		c.draw_circle(Vector2.ZERO, 128.0, Color(0, 0, 0.1, 0.26)))
	_rider = Node2D.new()
	_root.add_child(_rider)
	_ride = Sprite2D.new()
	_rider.add_child(_ride)
	_body = Sprite2D.new()
	_rider.add_child(_body)
	_hat = Sprite2D.new()
	_hat.texture = load("res://cenarios/ex_chapeu_frente.png")
	_body.add_child(_hat)
	_front = Sprite2D.new()
	_rider.add_child(_front)
	_spray = CPUParticles2D.new()
	_spray.texture = preload("res://mapa/estrela.png")
	_spray.amount = 26
	_spray.lifetime = 0.55
	_spray.local_coords = false
	_spray.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_spray.emission_rect_extents = Vector2(118, 6)
	_spray.direction = Vector2(0, -1)
	_spray.spread = 70.0
	_spray.gravity = Vector2(0, 620)
	_spray.initial_velocity_min = 90.0
	_spray.initial_velocity_max = 250.0
	_root.add_child(_spray)
	_title = UiKit.label("", 72, Color(1, 0.88, 0.35), Vector2(0, 120), Vector2(W, 90))
	_title.add_theme_constant_override("outline_size", 20)
	_title.z_index = 2000
	add_child(_title)
	_sub = UiKit.label("", 36, Color.WHITE, Vector2(0, 215), Vector2(W, 50))
	_sub.add_theme_constant_override("outline_size", 14)
	_sub.z_index = 2000
	add_child(_sub)
	_count = UiKit.label("0", 52, Color.WHITE, Vector2(1092, 30), Vector2(130, 64))
	_count.add_theme_constant_override("outline_size", 16)
	_count.z_index = 2000
	add_child(_count)
	var ap := _shape(func(c: CanvasItem) -> void: Art.apple(c), self)
	ap.position = Vector2(1062, 66)
	ap.scale = Vector2(1.5, 1.5)
	ap.z_index = 2000
	for k in 2:
		var b := ColorRect.new()
		b.position = Vector2(390, 48)
		b.size = Vector2(500, 20)
		b.color = Color(0.05, 0.05, 0.25, 0.6) if k == 0 else Color(0.35, 0.88, 0.42)
		b.z_index = 2000
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(b)
		_bar = b
	_status = _shape(func(c: CanvasItem) -> void:
		for i in _lives:
			c.draw_set_transform(Vector2(float(i) * 52.0, 0.0), 0.0, Vector2(0.85, 0.85))
			Art.heart(c)
		if _shield:
			c.draw_set_transform(Vector2(float(_lives) * 52.0 + 8.0, 0.0), 0.0, Vector2(0.8, 0.8))
			Art.shield_item(c)
		c.draw_set_transform(Vector2.ZERO), self)
	_status.position = Vector2(62, 140)
	_status.z_index = 2000
	visible = false


func set_status(lives: int, shield: bool) -> void:
	_lives = lives
	_shield = shield
	_status.queue_redraw()


## Macas derrubadas na batida voltam mais a frente, para pegar de novo.
func scatter(n: int) -> void:
	for i in n:
		_add("maca", _lanes[(_free + i / 4) % _lanes.size()], minf(ME + 4.0 + float(i) * 0.6, FAR))


func _shape(painter: Callable, parent: Node = null) -> ShapeS:
	var s: ShapeS = ShapeS.new()
	s.painter = painter
	(parent if parent != null else _root).add_child(s)
	return s


func start(theme: String, player: int, ease: float, hard: float) -> void:
	close()
	active = true
	visible = true
	_th = THEMES[theme]
	_ease = ease
	_hard = hard
	_len = Modes.length("descida", ease)
	_lanes = [-LANE, 0.0, LANE] if ease >= 0.8 else [-LANE * 0.7, LANE * 0.7]
	lane = 1
	_free = 1
	_px = _lanes[lane]
	_vmax = (5.6 if ease >= 0.8 else 4.2) * lerpf(1.0, hard, 0.7)
	_v = 2.5
	_t = 0.0
	_next = 7.0
	_side = 0.0
	_rows = 0
	_stage = 0
	_blend = 1.0
	_combo = 0
	score = 0
	hits = 0
	_h = 0.0
	_vh = 0.0
	_safe = 0.0
	_st = "run"
	_sky.vertex_colors = PackedColorArray([_th["sky"][0], _th["sky"][0], _th["sky"][1], _th["sky"][1]])
	for i in 2:
		_back[i].texture = load("res://cenarios/%s.png" % _th["back"])
		_back[i].position.y = HOR + 34.0 - _back[i].texture.get_height()
		_back[i].flip_h = i == 1          # copia espelhada: a emenda some
		_back[i].modulate = _th.get("tint", Color.WHITE)
		_back2[i].visible = false
	for k in [["track", "track"], ["line", "line"], ["outc", "out"], ["outd", "dark"], ["edge", "edge"]]:
		_mat.set_shader_parameter(k[0], _th[k[1]])
	_mat.set_shader_parameter("kind", _th["kind"])
	_mat.set_shader_parameter("lanes", float(_lanes.size()))
	_dress()
	var seat: Array = SEAT[_th["ride"]]
	var own := "res://personagens/tras_%d.png" % (player % 4)
	if ResourceLoader.exists(own):
		_body.texture = load(own)
		_body.scale = Vector2(0.74, 0.74)
		_body.position.y = -float(seat[1]) - _body.texture.get_height() * 0.37
	else:   # sem as artes da familia (copia do GitHub): piloto generico
		_body.texture = load("res://cenarios/piloto_%d.png" % (player % 4))
		_body.scale = Vector2.ONE
		_body.position.y = -float(seat[1]) - 70.0
	_hat.visible = _th["ride"] == "p_carrinho"
	_hat.scale = Vector2.ONE * (_body.texture.get_width() * 0.42 / _hat.texture.get_width())
	_hat.position = Vector2(0, -_body.texture.get_height() * 0.5 + _hat.texture.get_height() * _hat.scale.y * 0.22)
	_photo = Avatars.photo(player, 84.0)
	if _photo != null:
		_photo.position = Vector2(60, 26)
		_photo.z_index = 2000
		add_child(_photo)
	_title.text = _th["name"]
	_sub.text = "Setas: trocar de pista    OK: pular"
	Sound.play("phase")
	for z in range(3, 15, 3):   # a paisagem ja comeca cheia
		_scenery(float(z))
	_place()


## Assento em camadas: parte de tras, heroi, parte da frente. No treno o encosto (mais perto de nos) cobre o heroi.
func _dress() -> void:
	var ride: String = _th["ride"]
	var k: float = SEAT[ride][0]
	var tex: Texture2D = load("res://cenarios/%s.png" % ride)
	var y := 14.0 - tex.get_height() * k * 0.5
	_ride.flip_h = ride == "tras_nuvem"          # nuvem: outra camada fofa atras do heroi
	_ride.modulate = Color(0.88, 0.88, 1.0) if ride == "tras_nuvem" else Color.WHITE
	_front.scale = Vector2(k, k)
	if SEAT[ride].size() > 2:   # peca unica: inteira atras, a borda de baixo de novo na frente
		var h := float(tex.get_height())
		var cut := roundf(h * float(SEAT[ride][2]))
		var lip := AtlasTexture.new()
		lip.atlas = tex
		lip.region = Rect2(0, cut, tex.get_width(), h - cut)
		_ride.visible = true
		_ride.texture = tex
		_ride.scale = Vector2(k, k)
		_ride.position = Vector2(0, y)
		_front.texture = lip
		_front.position = Vector2(0, y + cut * 0.5 * k)
	else:
		_ride.visible = ride != "tras_treno"
		_front.texture = tex if ride == "tras_treno" else load("res://cenarios/%s_frente.png" % ride)
		_front.position = Vector2(0, y)
		_ride.texture = _front.texture if ride == "tras_nuvem" else tex
		_ride.scale = Vector2(k, k) * (0.94 if ride == "tras_nuvem" else 1.0)
		_ride.position = Vector2(0, y - (34.0 if ride == "tras_nuvem" else 0.0))
	var star: bool = _th["kind"] == 2
	_spray.texture = preload("res://mapa/estrela.png") if star else _drop()
	_spray.scale_amount_min = 0.14 if star else 0.25
	_spray.scale_amount_max = 0.42 if star else 0.75
	_spray.color = _th.get("spray", [Color("d9f6ff"), Color("ffffff"), Color("ffffff")][_th["kind"]])
	_spray.emitting = true


## Gota ou floco: bolinha branca macia.
func _drop() -> GradientTexture2D:
	var t: GradientTexture2D = _blob.duplicate()
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.6, Color(1, 1, 1, 0.9))
	t.gradient = g
	t.width = 32
	t.height = 32
	return t


func close() -> void:
	active = false
	visible = false
	if _spray != null:
		_spray.emitting = false
	for th in _things:
		th["n"].queue_free()
	_things.clear()
	if _photo != null:
		_photo.queue_free()
		_photo = null


func _add(kind: String, x: float, z: float, h: float = 0.0) -> void:
	var n: Node2D
	var sc := 1.9
	match kind:
		"maca":
			n = _pic("d_maca")
			sc = 0.80
		"d_tora", "d_pedra", "d_gelo", "d_boneco":
			n = _pic(kind)
			sc = {"d_tora": 1.05, "d_pedra": 1.10, "d_gelo": 1.05, "d_boneco": 0.95}[kind]
		"portao" when _th.has("gate"):   # chegada com a cara da fase: um de cada lado da pista
			var half := _pic(_th["gate"])
			var other := Sprite2D.new()
			other.texture = half.texture
			other.flip_h = true
			other.offset = half.offset
			other.position = Vector2(360, 0)
			half.offset.x = -180.0
			other.offset.x = -180.0
			half.add_child(other)
			n = half
			sc = 620.0 / float(half.texture.get_height()) * 1.5
		"rampa", "side", "portao", "raio":
			var tex: String = _th["side"] if kind == "side" else kind
			if kind == "side" and _th.has("sides"):
				var list: Array = _th["sides"][_stage]
				for k in 4:
					tex = list[randi() % list.size()]
					if tex != _last_side:
						break
				_last_side = tex
			n = _pic(tex)
			sc = {"rampa": 1.1, "side": 2.6, "portao": 3.0, "raio": 1.3}[kind]
		_ when kind.begins_with("p_"):
			n = _pic(kind)
			sc = 220.0 / float((n as Sprite2D).texture.get_width())
		_:
			n = _shape(func(c: CanvasItem) -> void: Art.obstacle(c, kind))
			sc = 2.3
	if kind == "side":
		sc *= 277.0 / float((n as Sprite2D).texture.get_height())   # todos os enfeites na mesma altura
		sc *= randf_range(0.80, 1.25)
		(n as Sprite2D).flip_h = x < 0.0   # os bichos dos lados olham para a pista
		sc *= SIDE_H.get(_last_side if _th.has("sides") else "", 1.0)
		if _th.has("sides") and _last_side in FLOATS:
			h = randf_range(170.0, 380.0)
	if not kind in ["maca", "rampa", "portao"] and not (kind == "side" and h > 0.0):   # sombra no chao, atras da peca
		var sh := Sprite2D.new()
		sh.texture = _blob
		sh.show_behind_parent = true
		var wd: float = 190.0 if not n is Sprite2D else float((n as Sprite2D).texture.get_width())
		sh.scale = Vector2(wd / 64.0 * 1.15, wd / 64.0 * 0.30)
		n.add_child(sh)
	_things.append({"n": n, "x": x, "z": z, "kind": kind, "h": h, "sc": sc, "done": false, "vh": 0.0, "vx": 0.0})


func _pic(tex: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://cenarios/%s.png" % tex)
	s.offset = Vector2(0, -s.texture.get_height() * 0.5)
	_root.add_child(s)
	return s


func _scenery(z: float) -> void:
	for q in [-1.0, 1.0]:
		_add("side", q * randf_range(960.0, 1500.0), z + randf_range(-0.6, 0.6))


## Uma fileira: uma ou duas pistas fechadas, macas na livre e, as vezes, rampa com macas no ar.
func _row() -> void:
	_rows += 1
	var n := _lanes.size()
	if _rows % 5 == 0:
		_add("rampa", _lanes[_free], FAR)
		for i in 4:
			_add("maca", _lanes[_free], FAR + 0.9 + float(i) * 0.75, 120.0 + sin(float(i) / 3.0 * PI) * 110.0)
		for i in n:
			if i != _free:
				_add("maca", _lanes[i], FAR + 1.0)
				_add("maca", _lanes[i], FAR + 1.8)
		return
	var old := _free
	_free = clampi(old + [-1, 1][randi() % 2], 0, n - 1)
	var closed: Array = []
	for i in n:
		if i != _free:
			closed.append(i)
	if closed.size() > 1 and (_rows < 4 or randf() > clampf(_hard * 0.55, 0.3, 0.85)):
		closed = [old] if old != _free else [closed[randi() % closed.size()]]
	for i in closed:
		_add(_th["obs"][randi() % _th["obs"].size()], _lanes[i], FAR)
	for i in 3:
		_add("maca", _lanes[_free], FAR - 0.5 + float(i) * 0.7)


func auto_play() -> void:
	var best := 1e9
	var blocked: Array = []
	for th in _things:
		if th["kind"] in ["maca", "rampa", "side", "portao"] or th["z"] < ME:
			continue
		if th["z"] < best - 0.3:
			best = th["z"]
	for th in _things:
		if not th["kind"] in ["maca", "rampa", "side", "portao"] and absf(th["z"] - best) < 0.4:
			blocked.append(_lanes.find(th["x"]))
	if best > 6.5 or not lane in blocked:
		return
	for d in [1, -1, 2, -2]:
		if lane + d >= 0 and lane + d < _lanes.size() and not (lane + d) in blocked:
			_steer(1 if d > 0 else -1)
			return


func _steer(d: int) -> void:
	var to := clampi(lane + d, 0, _lanes.size() - 1)
	if to != lane:
		lane = to
		Sound.play("blip")


func update(delta: float, auto: bool) -> void:
	if not active:
		return
	_t += delta
	if auto:
		auto_play()
	elif _st == "run":
		if Input.is_action_just_pressed("left"):
			_steer(-1)
		elif Input.is_action_just_pressed("right"):
			_steer(1)
		if Input.is_action_just_pressed("jump") and _h <= 0.0:
			_vh = 620.0
			Sound.play("jump")
	_safe -= delta
	_v = move_toward(_v, _vmax * (1.0 + 0.25 * _t / _len) if _st == "run" else 2.0, delta * 2.6)
	_scroll = fmod(_scroll + _v * delta, 1000.0)
	_bend = sin(_t * 0.42) * 330.0 + sin(_t * 0.23 + 1.0) * 160.0
	_mat.set_shader_parameter("scroll", _scroll)
	_mat.set_shader_parameter("bend", _bend)
	if _h > 0.0 or _vh > 0.0:
		_vh -= 1500.0 * delta
		_h = maxf(_h + _vh * delta, 0.0)
		if _h <= 0.0:
			_vh = 0.0
			Sound.play("land")
	# no fim, o heroi vai sozinho para o meio e passa por baixo do arco
	_px = lerpf(_px, _lanes[lane] if _st == "run" else 0.0, minf(1.0, (11.0 if _st == "run" else 4.0) * delta))
	if _st == "run":
		_next -= _v * delta
		if _next <= 0.0 and _t < _len:
			_next = maxf(4.4 / lerpf(1.0, _hard, 0.6), _v * (0.72 if _ease >= 0.8 else 1.15)) + (2.6 if _rows % 5 == 4 else 0.0)
			_row()
		if _t >= _len and _things.all(func(th: Dictionary) -> bool: return th["kind"] in ["side", "portao"] or th["z"] < ME):
			_st = "gate"
			_add("portao", 0.0, FAR)
	_update_stage(delta)
	_side -= _v * delta
	if _side <= 0.0:
		_side = 1.7 if _th.has("sides") else 2.1
		_scenery(FAR)
	_advance(delta)
	_place()
	if _t > 3.2 and _st != "end":
		_title.text = ""
		_sub.text = ""
	_count.text = str(score)
	_bar.size.x = 500.0 * clampf(_t / _len, 0.0, 1.0)
	if _st == "end":
		_end_t += delta
		if _end_t > 2.4:
			close()
			finished.emit(hits == 0)


## Tres trechos: a cada um, outros enfeites e (nas descidas novas) outra hora do dia e outro horizonte.
func _update_stage(delta: float) -> void:
	var st := clampi(int(3.0 * _t / _len), 0, 2)
	if st != _stage:
		_stage = st
		if _th.has("later"):
			_from = _look_of(st - 1)
			_blend = 0.0
			for i in 2:
				_back2[i].texture = load("res://cenarios/%s.png" % _th["later"][st - 1]["back"])
				_back2[i].position.y = _back[i].position.y
				_back2[i].flip_h = i == 1
				_back2[i].visible = true
	if _blend >= 1.0:
		return
	_blend = minf(_blend + delta / 2.0, 1.0)
	var to := _look_of(_stage)
	var top: Color = _from["sky"][0].lerp(to["sky"][0], _blend)
	var bot: Color = _from["sky"][1].lerp(to["sky"][1], _blend)
	_sky.vertex_colors = PackedColorArray([top, top, bot, bot])
	_mat.set_shader_parameter("outc", _from["out"].lerp(to["out"], _blend))
	_mat.set_shader_parameter("outd", _from["dark"].lerp(to["dark"], _blend))
	var tint: Color = _from["tint"].lerp(to["tint"], _blend)
	for i in 2:
		_back[i].modulate = tint
		_back2[i].modulate = Color(tint, _blend)
		if _blend >= 1.0:
			_back[i].texture = _back2[i].texture
			_back2[i].visible = false


func _look_of(st: int) -> Dictionary:
	if st == 0:
		return {"sky": _th["sky"], "out": _th["out"], "dark": _th["dark"], "tint": _th.get("tint", Color.WHITE)}
	return _th["later"][st - 1]


func _advance(delta: float) -> void:
	var i := _things.size() - 1
	while i >= 0:
		var th: Dictionary = _things[i]
		if th["vh"] != 0.0:   # batido: voa girando para a frente e para o lado
			th["vh"] -= 1500.0 * delta
			th["h"] += th["vh"] * delta
			th["x"] += th["vx"] * delta
			th["z"] += 3.0 * delta
			th["n"].rotation += signf(th["vx"]) * 9.0 * delta
			if th["h"] < -40.0:
				th["z"] = -1.0
		else:
			th["z"] -= _v * delta
		if not th["done"] and th["z"] <= ME + 0.12 and th["kind"] != "side":
			th["done"] = true
			var aside := absf(float(th["x"]) - _px) > LANE * 0.52
			match th["kind"]:
				"maca":
					if not aside and absf(float(th["h"]) - _h) < 115.0:
						score += 1
						_combo += 1
						apple.emit(mini(1 + _combo / 8, 4))
						th["z"] = -1.0
				"rampa":
					if not aside and _h < 40.0:
						_vh = 760.0
						Sound.play("zip")
				"portao":
					_st = "end"
					_end_t = 0.0
					_title.text = "Descida completa!"
					_sub.text = "%d maçãs" % score + ("  e um escudo de prêmio!" if hits == 0 else "!")
					Sound.play("star")
				_:
					if not aside and _h < 85.0 and _safe <= 0.0:
						hits += 1
						_combo = 0
						_safe = 1.2
						_v *= 0.4
						th["vh"] = 900.0
						th["vx"] = 900.0 * (1.0 if _px < 0.0 or (_px < 1.0 and randf() < 0.5) else -1.0)
						th["z"] = ME + 0.25
						Sound.play("hit")
						bumped.emit()
						if not active:
							return
		if th["z"] < 0.72:
			th["n"].queue_free()
			_things.remove_at(i)
		i -= 1


func _screen(x: float, z: float, h: float) -> Vector2:
	var q := 1.0 - 1.0 / z
	return Vector2(W * 0.5 + x / z + _bend * q * q, HOR + GH / z - h / z * 1.4)


func _place() -> void:
	for i in 2:
		_back[i].position.x = -fposmod(_bend * 0.35 + 640.0, W) + float(i) * W
		_back2[i].position.x = _back[i].position.x
	for th in _things:
		var z: float = th["z"]
		var n: Node2D = th["n"]
		var sc: float = th["sc"] / z
		n.position = _screen(th["x"], z, float(th["h"]) + (28.0 if th["kind"] == "maca" else 0.0))
		n.scale = Vector2(sc, sc)
		n.z_index = int(1500.0 - z * 80.0)
		n.modulate.a = clampf((FAR + 0.5 - z) * 0.9, 0.0, 1.0)
	var p := _screen(_px, ME, 0.0)
	var lean := clampf((_lanes[lane] - _px) / LANE, -1.0, 1.0) if _st == "run" else 0.0
	_mat.set_shader_parameter("wave", fmod(_t * 0.10, 1.0))
	_spray.position = p + Vector2(0, 4)
	_spray.emitting = _h <= 0.0 and _st != "end"
	_spray.z_index = int(1500.0 - ME * 80.0) + 1
	_body.rotation = -lean * 0.16 + sin(_t * 5.0) * 0.02      # o corpo balanca um pouco solto do assento
	_shadow.position = p
	_shadow.z_index = int(1500.0 - ME * 80.0) - 1
	_shadow.scale = Vector2.ONE * (1.0 - clampf(_h / 700.0, 0.0, 0.5))
	_rider.z_index = int(1500.0 - ME * 80.0)
	_rider.position = p + Vector2(0, 14.0 - _h + sin(_t * 13.0) * (2.5 if _h <= 0.0 else 0.0))
	_rider.rotation = lean * 0.24 + (sin(_t * 30.0) * 0.18 if _safe > 0.7 else 0.0)
	_rider.modulate.a = 0.55 if _safe > 0.0 and int(_t * 14.0) % 2 == 0 else 1.0
