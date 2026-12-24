extends Node2D
## Corrida Maluca - corrida lateral para criancas pequenas.
## Aventura: 20 fases em 4 mundos (data/worlds.gd), com chefao no fim de cada mundo e um final.
## Os outros modos (infinita, desafio do dia, revezamento, treino) seguem sem linha de chegada.
## Pular (A/X/seta para cima/OK), abaixar (B/Y/seta para baixo).
## Tudo e criado por codigo; a arte vem de art.gd.

const ShapeS = preload("res://shape.gd")
const Players = preload("res://data/players.gd")
const Biomes = preload("res://data/biomes.gd")
const RunConfig = preload("res://core/run_config.gd")
const World = preload("res://game/world.gd")
const Director = preload("res://game/director.gd")
const Art = preload("res://art.gd")
const Avatars = preload("res://game/avatars.gd")
const UiKit = preload("res://screens/ui_kit.gd")
const Hud = preload("res://screens/hud.gd")
const Menu = preload("res://screens/menu.gd")
const Board = preload("res://screens/board.gd")
const GameOver = preload("res://screens/gameover.gd")
const CardGrid = preload("res://screens/card_grid.gd")
const Wardrobe = preload("res://screens/wardrobe.gd")
const Album = preload("res://screens/album.gd")
const InfoPanel = preload("res://screens/info_panel.gd")
const Confirm = preload("res://screens/confirm.gd")
const Pet = preload("res://game/pet.gd")
const Worlds = preload("res://data/worlds.gd")
const Niveis = preload("res://data/niveis.gd")
const MapScreen = preload("res://screens/map.gd")
const PhaseCard = preload("res://screens/phase_card.gd")
const Ending = preload("res://screens/ending.gd")
const Challenge = preload("res://game/challenge.gd")
const Scares = preload("res://game/scares.gd")
const Modes = preload("res://data/modes.gd")
const Voo = preload("res://game/voo.gd")
const Fuga = preload("res://game/fuga.gd")
const Descida = preload("res://game/descida.gd")
const Story = preload("res://game/story.gd")
const Ladrao = preload("res://game/ladrao.gd")
const Canhao = preload("res://game/canhao.gd")
const Semaforo = preload("res://game/semaforo.gd")
const Surpresa = preload("res://game/surpresa.gd")
const Movimentos = preload("res://game/movimentos.gd")
const Quests = preload("res://data/quests.gd")
const Costumes = preload("res://data/costumes.gd")
const Boss = preload("res://game/boss.gd")
const PET_MIN_APPLES := 20     # macas na corrida para o companheiro aparecer
const MOUNT_MIN_APPLES := 45
const Bosses = preload("res://data/bosses.gd")
const Achievements = preload("res://data/achievements.gd")

const W := 1280.0
const H := 720.0
const GROUND_Y := 596.0
const HERO_X := 270.0
const GRAVITY := 2400.0
const JUMP_V := -1050.0
const MAX_LIVES := 5
const START_LIVES := 3
const SUPER_TIME := 7.0
const PHASE_TIME := 28.0       # relogio da dificuldade; a duracao real das fases esta em Worlds.length
const SPRINT_TIME := 8.0       # reta final: os ultimos segundos de cada fase
const BOSS_AT := 14.0          # corrida infinita: quando o chefao aparece
const MAX_ADAPT := 1.6         # desafio maximo (nivel da pessoa x ajuste automatico)

enum State { MENU, PLAY, OVER, BOARD, SCREEN, CLEAR, DESCENT }


class Part:
	var node: Node2D
	var vel: Vector2 = Vector2.ZERO
	var life: float = 0.0
	var max_life: float = 1.0
	var grav: float = 0.0


var state: int = State.MENU
var sel: int = 0
var stumble_t: float = 0.0
var autotest: bool = false
var fuzz := false            # teste: aperta botoes ao acaso (--fuzz)
var fuzz_t := 0.0
var fuzz_log := ""
var demo: bool = false       # modo demonstracao: piloto automatico, nada e gravado

var t: float = 0.0
var speed: float = 0.0
var score: float = 0.0
var lives: int = START_LIVES
var hero_y: float = 0.0
var hero_vy: float = 0.0
var on_ground: bool = true
var ducking: bool = false
var invul: float = 0.0
var super_t: float = 0.0
var run_t: float = 0.0
var jump_buf: float = 0.0
var play_time: float = 0.0
var cfg = RunConfig.for_player(0)   # parametros da corrida atual
var dtime: float = 0.0   # relogio de dificuldade (play_time x facilidade)
var dphase: int = 0
var over_t: float = 0.0
var new_record: bool = false
var shake: float = 0.0
var back_cd: float = 0.0

# mundo
var world: World
var director = Director.new()   # obstaculos, passaros e itens
var fade: ColorRect
var phase: int = 0
var shield: bool = false
var shield_node: Node2D
var streak: int = 0
var mult: int = 1
var beat_t: float = 0.0
var parts: Array = []
var part_i: int = 0

# heroi em jogo
var hero: Dictionary = {}
var aura_node: Node2D

# interface (telas em screens/)
var ui: CanvasLayer
var hud: Hud
var menu: Menu
var board: Board
var over: GameOver
var extras: CardGrid
var relay_setup: CardGrid
var wardrobe
var album: Album
var info: InfoPanel
var confirm: Confirm
var board_from_extras := false
var confirm_quit := false     # true = fechar o jogo; false = sair da corrida
var active_screen
var toast_label: Label
var toast_t := 0.0

# modos de corrida e extras
var run_mode := "normal"      # normal (aventura) | endless | practice | relay | daily
var last_mode := "normal"
var mounted := false
var pet_on := false
var pet: Pet
var boss: Boss
var boss_cycle := -1
var pet_avail := false      # tem o companheiro e ele esta equipado
var mount_avail := false
var super_len := 7.0
var goal_t := 0.0
# aventura
var map: MapScreen
var card: PhaseCard
var ending: Ending
var challenge: Challenge
var scares: Scares
var adventure := false
var phase_t := 0.0            # relogio da fase atual
var phase_apples := 0
var phase_hits := 0
var boss_done := false
var sprinting := false
var finish_node: Node2D
var voo: Voo                  # modos de jogo no meio da fase (data/modes.gd)
var fuga: Fuga
var descida: Descida
var mid_st := 0               # modo da fase: 0 ainda nao, 1 acontecendo, 2 ja foi
var story                     # game/story.gd: como cada modo comeca e termina
var _monster := ""
var ladrao                    # game/ladrao.gd
var semaforo                  # game/semaforo.gd
var surpresa                  # game/surpresa.gd (galinha maluca)
var mv                        # game/movimentos.gd
var lesson_t := 0.0           # > 0: a galinha vai ensinar um movimento
var postcard: Sprite2D
var canhao                    # game/canhao.gd
var late_done := false        # o segundo modo da fase (Modes.LATE) ja comecou
var portal: Sprite2D          # Cidade do Outro Lado: atravessado na metade da fase
var portal_st := 0            # 0 ainda nao, 1 chegando, 2 atravessado
var clear_t := 0.0
var phase_len := 45.0         # duracao da fase atual (s)
var adapt := 1.0              # ajuste automatico (Save.skill), so na aventura
var ice_t := 0.0              # > 0: escorregando no gelo
var relay: Array = []
var relay_idx := 0
var relay_scores: Array = []
var relay_pick: Array = [true, true, false, false]


# =============================================================== inicializacao

func _ready() -> void:
	randomize()
	autotest = "--autotest" in OS.get_cmdline_user_args()
	fuzz = autotest and "--fuzz" in OS.get_cmdline_user_args()
	Save.enabled = not autotest
	_setup_input()
	_build_world()
	_build_ui()
	_show_menu()
	if autotest:
		print("AUTOTEST iniciado: ", OS.get_cmdline_user_args())
		Sound.set_music_on(true)
		var args := OS.get_cmdline_user_args()
		for a in args:
			if a.begins_with("--shots="):
				var sh := a.substr(8).split(":")
				var cam = load("res://tools/fotos_teste.gd").new()
				cam.path = sh[0]
				cam.every = float(sh[1])
				cam.total = int(sh[2])
				cam._skip = int(sh[3]) if sh.size() > 3 else 0
				add_child(cam)
		if "--cat" in args:
			sel = 1
		if "--gravar" in args:
			var grava = load("res://tools/gravar_demo.gd").new()
			grava.main = self
			add_child.call_deferred(grava)
		for a in args:
			if a.begins_with("--p="):
				sel = int(a.substr(4))
		for a in args:
			if a.begins_with("--lv="):
				Save.player(sel)["level"] = int(a.substr(5))
		var test_mode := "normal"
		for a in args:
			if a.begins_with("--mode="):
				test_mode = a.substr(7)
		if "--help-items" in args:
			Save.player(sel)["apples"] = 50
			for it in Costumes.LIST:
				if it["slot"] == "pet" or it["slot"] == "mount":
					Save.player(sel)["costumes"].append(it["id"])
					Save.set_equipped(sel, it["slot"], it["id"])
		if "--rich" in args:
			for pi in Players.count():
				Save.player(pi)["apples"] = 999
				for it in Costumes.LIST:
					if not Save.owns(pi, it["id"]):
						Save.player(pi)["costumes"].append(it["id"])
					Save.set_equipped(pi, it["slot"], it["id"])
				for ach in Achievements.LIST.slice(0, 7):
					Save.add_sticker(pi, ach["id"])
		if "--board" in args:
			var td := Time.get_date_string_from_system()
			Save.data["players"][0]["history"] = [[120, "2020-01-01", 1], [340, "2020-01-01", 2], [210, "2020-01-02", 1], [560, "2020-01-03", 3], [430, "2020-01-03", 2], [90, td, 1], [300, td, 2]]
			Save.data["players"][1]["history"] = [[80, "2020-01-01", 1], [150, "2020-01-02", 1], [620, "2020-01-03", 3], [330, "2020-01-03", 2], [410, td, 2]]
			_open_board()
			if "--page2" in args:
				board._show(1)
		elif "--screen=confirm" in args:
			_ask_exit(true)
		elif "--relay-test" in args:
			relay = [0, 1, 2]
			relay_scores = [1200, 900, 1500]
			_relay_finish()
		elif "--screen=menu" in args:
			return
		elif "--screen=extras" in args:
			menu.sel = sel
			_open_extras()
		elif "--screen=wardrobe" in args:
			menu.sel = sel
			_open_screen(wardrobe)
			wardrobe.open_for(sel)
		elif "--screen=album" in args:
			menu.sel = sel
			_open_screen(album)
			album.open(sel)
		elif "--screen=relay" in args:
			menu.sel = sel
			_open_screen(relay_setup)
			relay_setup.open("Quem vai jogar?", _relay_items(), 0)
		else:
			var first := 0
			for a in args:
				if a.begins_with("--phase="):
					first = int(a.substr(8)) - 1
			if "--screen=map" in args:
				Save.open_world(sel, 2)
				for tp in 7:
					Save.add_phase_stars(sel, tp, [7, 3, 5, 1][tp % 4])
				_open_map()
				return
			if "--screen=travel" in args:
				_open_screen(map)
				var tf := first if first > 0 else 3
				for tp in tf + 1:
					Save.add_phase_stars(sel, tp, [7, 3, 5, 1][tp % 4])
				map.open_travel(sel, tf, tf + 1)
				return
			if "--screen=ending" in args:
				_open_screen(ending)
				ending.open(sel, 4321, 31, 45, true)
				return
			_start_game(test_mode, first)
			for a in args:
				if a.begins_with("--pt="):
					phase_t = float(a.substr(5))
				if a.begins_with("--t="):
					play_time = float(a.substr(4))
				elif a.begins_with("--cyc="):
					world.cycle = float(a.substr(6))
			if "--super" in args:
				var it := Director.Item.new()
				it.kind = 2
				it.x = 300.0
				it.y = 500.0
				it.node = Node2D.new()
				_collect(it)
			if "--help-items" in args:
				Progress.run["apples"] = 60
				director._pet_cd = 1.0
				director._mount_cd = 6.0
			if "--over" in args:
				score = 123.0
				_game_over()


func _act(action: String, keys: Array, buttons: Array, axes: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.5)
	for k in keys:
		var e := InputEventKey.new()
		e.keycode = k as Key
		InputMap.action_add_event(action, e)
	for b in buttons:
		var j := InputEventJoypadButton.new()
		j.button_index = b as JoyButton
		InputMap.action_add_event(action, j)
	for a in axes:
		var m := InputEventJoypadMotion.new()
		m.axis = a[0] as JoyAxis
		m.axis_value = a[1]
		InputMap.action_add_event(action, m)


func _setup_input() -> void:
	_act("jump", [KEY_UP, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_W], [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]])
	_act("duck", [KEY_DOWN, KEY_S], [JOY_BUTTON_B, JOY_BUTTON_Y, JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]])
	_act("left", [KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [[JOY_AXIS_LEFT_X, -1.0]])
	_act("right", [KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [[JOY_AXIS_LEFT_X, 1.0]])
	_act("music", [KEY_M], [JOY_BUTTON_BACK], [])
	_act("ok", [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE], [JOY_BUTTON_A, JOY_BUTTON_X], [])
	_act("cancel", [KEY_BACKSPACE], [JOY_BUTTON_B, JOY_BUTTON_Y], [])
	_act("nav_up", [KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [[JOY_AXIS_LEFT_Y, -1.0]])
	_act("nav_down", [KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [[JOY_AXIS_LEFT_Y, 1.0]])
	_act("menu", [KEY_MENU, KEY_TAB], [JOY_BUTTON_START], [])


func _shape(parent: Node, painter: Callable, pos: Vector2 = Vector2.ZERO) -> ShapeS:
	var s: ShapeS = ShapeS.new()
	s.painter = painter
	s.position = pos
	parent.add_child(s)
	return s


func _build_world() -> void:
	world = World.new()
	add_child(world)
	world.setup()
	director.setup(world.obs_root, world.item_root)
	director.hit.connect(_on_obstacle_hit)
	director.smashed.connect(_on_obstacle_smashed)
	director.item_taken.connect(_collect)
	director.zone_touched.connect(_on_zone)
	director.broke.connect(_on_broke)
	mv = Movimentos.new()
	add_child(mv)
	mv.setup(world.fx_root)
	pet = Pet.new()
	world.hero_root.add_child(pet)
	pet.setup()
	boss = Boss.new()
	world.obs_root.add_child(boss)
	boss.setup()
	boss.defeated.connect(_on_boss_defeated)
	boss.damaged.connect(_on_boss_damaged)
	boss.missed.connect(func() -> void: _banner("Há há há! Tente de novo!", 1.4))
	finish_node = _shape(world.obs_root, func(c: CanvasItem) -> void: Art.finish(c))
	finish_node.visible = false
	voo = Voo.new()
	add_child(voo)
	voo.setup(world.obs_root, world.fx_root, world.hero_root, director)
	voo.ringed.connect(_on_ring)
	voo.bumped.connect(func() -> void:
		if invul <= 0.0 and super_t <= 0.0 and cfg.collisions:
			_hit())
	voo.ended.connect(_on_voo_end)
	fuga = Fuga.new()
	add_child(fuga)
	fuga.setup(world.obs_root, world.fx_root, director)
	fuga.caught.connect(_on_caught)
	fuga.ended.connect(_on_fuga_end)
	ladrao = Ladrao.new()
	add_child(ladrao)
	ladrao.setup(world.obs_root, director)
	ladrao.ended.connect(_on_thief_end)
	canhao = Canhao.new()
	add_child(canhao)
	canhao.setup(world.obs_root, world.fx_root)
	surpresa = Surpresa.new()
	add_child(surpresa)
	surpresa.setup(world.obs_root, world.fx_root, director)
	surpresa.say.connect(func(line: String, text: String) -> void:
		Sound.say_now(line)
		_banner(text, 2.0))
	surpresa.burst.connect(func(pos: Vector2, color: Color) -> void: _burst(pos, color, 14, 360.0))
	semaforo = Semaforo.new()
	add_child(semaforo)
	semaforo.setup(world.fx_root, director)
	semaforo.say.connect(func(line: String, text: String) -> void:
		Sound.say_now(line)
		_banner(text, 1.8))
	semaforo.failed.connect(func() -> void: _hit())
	semaforo.passed.connect(func() -> void:
		score += 100.0
		Progress.add_run_apples(5)
		_burst(Vector2(HERO_X, 460), Color(0.4, 1.0, 0.5), 16, 320.0))
	postcard = Sprite2D.new()
	postcard.visible = false
	postcard.position = Vector2(1080, 430)
	postcard.rotation = 0.12
	postcard.z_index = 5
	world.fx_root.add_child(postcard)
	canhao.popped.connect(_on_popped)
	canhao.ended.connect(_on_cannon_end)
	story = Story.new()
	add_child(story)
	story.setup(world.obs_root, world.fx_root, director)
	story.go.connect(_launch_mid)
	story.say.connect(func(line: String, text: String) -> void:
		_banner(text.get_slice("!", 0) + "!", 2.4)   # na tela so a primeira parte; a voz conta o resto
		Sound.say_now(line))
	portal = Sprite2D.new()
	portal.visible = false
	world.obs_root.add_child(portal)
	world.other.roared.connect(func() -> void: Sound.play("chuvisco"))
	for i in 64:
		var p := Part.new()
		p.node = _shape(world.fx_root, func(c: CanvasItem) -> void: Art.dot(c))
		p.node.visible = false
		parts.append(p)


func _on_obstacle_hit(_o) -> void:
	if state != State.PLAY:
		return
	if fuga.chasing:   # na fuga, tropecar aproxima o monstro em vez de tirar vida
		fuga.stumble()
		phase_hits += 1
		streak = 0
		_set_mult(1)
		invul = 1.1
		stumble_t = 0.4
		shake = 0.3
		speed *= 0.8
		Sound.play("hit")
		_banner("Corre! Ele está chegando!", 1.2)
		return
	if ladrao.active:
		ladrao.stumble()
	_hit()


func _on_obstacle_smashed(o) -> void:
	if state != State.PLAY:
		return
	score += 20.0
	shake = 0.15
	_burst(o.node.position, Color(1, 0.9, 0.3), 10, 320.0)
	Events.obstacle_smashed.emit()


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	fade = ColorRect.new()
	fade.color = Color(1, 1, 1, 0.0)
	fade.size = Vector2(W, H)
	fade.visible = false
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	descida = Descida.new()
	ui.add_child(descida)
	descida.setup()
	descida.finished.connect(_on_descent_end)
	descida.apple.connect(func(m: int) -> void: Events.apple_collected.emit(m))
	descida.bumped.connect(_on_descent_hit)
	hud = Hud.new()
	ui.add_child(hud)
	hud.setup()
	scares = Scares.new()
	add_child(scares)
	scares.setup()
	challenge = Challenge.new()
	ui.add_child(challenge)
	challenge.setup()
	challenge.won.connect(boss._on_challenge_won)
	challenge.lost.connect(boss._on_challenge_lost)
	challenge.showed.connect(boss.mimic)
	challenge.struck.connect(_on_boss_struck)
	boss.challenge = challenge
	card = PhaseCard.new()
	ui.add_child(card)
	card.setup()
	menu = Menu.new()
	ui.add_child(menu)
	menu.setup()
	menu.start_requested.connect(_on_start_requested)
	menu.board_requested.connect(_open_board)
	over = GameOver.new()
	ui.add_child(over)
	over.setup()
	board = Board.new()
	ui.add_child(board)
	board.setup()
	menu.extras_requested.connect(_open_extras)
	extras = CardGrid.new()
	ui.add_child(extras)
	extras.cols = 6
	extras.gap = 14.0
	extras.card = Vector2(188, 236)
	extras.origin = Vector2(41, 118)
	extras.setup()
	extras.chosen.connect(_on_extras_chosen)
	extras.closed.connect(_show_menu)
	relay_setup = CardGrid.new()
	ui.add_child(relay_setup)
	relay_setup.cols = Players.count() + 1
	relay_setup.gap = 18.0
	relay_setup.card = Vector2(minf(222.0, (1180.0 - 18.0 * float(Players.count())) / float(Players.count() + 1)), 300)
	relay_setup.origin = Vector2(640.0 - (relay_setup.card.x * float(Players.count() + 1) + 18.0 * float(Players.count())) / 2.0, 206)
	relay_setup.setup()
	relay_setup.chosen.connect(_on_relay_chosen)
	relay_setup.closed.connect(_open_extras)
	wardrobe = Wardrobe.new()
	ui.add_child(wardrobe)
	wardrobe.setup()
	wardrobe.closed.connect(_open_extras)
	album = Album.new()
	ui.add_child(album)
	album.setup()
	album.closed.connect(_open_extras)
	info = InfoPanel.new()
	ui.add_child(info)
	info.setup()
	info.closed.connect(_show_menu)
	map = MapScreen.new()
	ui.add_child(map)
	map.setup()
	map.go.connect(_on_map_go)
	map.closed.connect(_show_menu)
	ending = Ending.new()
	ui.add_child(ending)
	ending.setup()
	ending.closed.connect(_show_menu)
	confirm = Confirm.new()
	ui.add_child(confirm)
	confirm.setup()
	confirm.answered.connect(_on_confirm)
	toast_label = UiKit.label("", 40, Color(1, 0.95, 0.5), Vector2(0, 12), Vector2(W, 56))
	ui.add_child(toast_label)
	Events.sticker_unlocked.connect(_on_sticker)
	Events.quest_completed.connect(func(_p: int) -> void: _toast("Desafio do dia cumprido! +%d maçãs" % Quests.REWARD))


func _on_start_requested(player: int) -> void:
	sel = player
	_open_map()


# ================================================================== salvar

# =============================================================== estados

func _clear_dynamic() -> void:
	surpresa.stop()
	mv.reset()
	lesson_t = 0.0
	director.clear()
	for p in parts:
		p.life = 0.0
		p.node.visible = false
	pet.stop()
	boss.reset()
	boss_cycle = -1
	finish_node.visible = false
	portal.visible = false
	portal_st = 0
	_stop_modes()
	world.visible = true
	descida.close()
	card.close()
	world.storm_on = false
	_set_sprint(false)
	if not hero.is_empty():
		hero["root"].queue_free()
		hero = {}
	super_t = 0.0
	if aura_node != null:
		aura_node.queue_free()
		aura_node = null
	if shield_node != null:
		shield_node.queue_free()
		shield_node = null


func _start_demo() -> void:
	if state != State.MENU and not demo:
		return
	demo = true
	Save.enabled = false
	sel = menu.sel
	_start_game("endless")
	play_time = 100.0


func _show_menu() -> void:
	demo = false
	Save.enabled = not autotest
	Progress.mode = "normal"
	relay.clear()
	state = State.MENU
	active_screen = null
	_clear_dynamic()
	phase = 0
	world.set_biome(0)
	menu.open()
	extras.sel = 0
	board.close()
	for sc in [extras, relay_setup, wardrobe, album, info, map, ending]:
		sc.close()
	hud.visible = false
	over.visible = false
	world.shadow.visible = false
	world.position = Vector2.ZERO
	speed = 120.0


func _start_game(mode: String = "normal", first_phase: int = 0) -> void:
	run_mode = mode
	adventure = mode == "normal"
	if mode != "relay":
		last_mode = mode
	cfg = RunConfig.for_player(sel)
	adapt = _challenge()
	if mode == "practice":
		cfg.collisions = false
	if mode == "daily":
		cfg.seed = Quests.today_seed()
	Progress.mode = mode
	# companheiro e montaria nao comecam com a crianca: aparecem como itens no meio da corrida
	mount_avail = Save.equipped(sel, "mount") == "orion" and Save.owns(sel, "orion") and Avatars.has_mount(sel)
	pet_avail = Costumes.pet_of(sel) != ""
	if pet_avail:
		director.pet_id = Costumes.pet_of(sel)
	mounted = false
	pet_on = false
	Progress.set_mounted(false)
	_clear_dynamic()
	mv.level = Save.level(sel)
	mv.world = Worlds.COUNT if mode == "practice" else Save.worlds_open(sel) - 1
	state = State.PLAY
	menu.close()
	map.close()
	over.visible = false
	board.close()
	var phase_text := "Fase 1: %s" % Biomes.name_of(0)
	if mode == "practice":
		phase_text = "Voltar: sair do treino"
	hud.start(sel, phase_text)
	if mode == "daily":
		hud.set_goal("Desafio: " + Quests.today_text())
	hud.set_practice(mode == "practice")
	world.shadow.visible = true
	Avatars.expedition = false
	hero = Avatars.build_hero(sel, world.hero_root, true)
	var rt: Node2D = hero["root"]
	var hs: float = Players.hero_scale(sel)
	rt.scale = Vector2(hs, hs)
	aura_node = _shape(world.hero_root, func(c: CanvasItem) -> void: Art.aura(c))
	aura_node.visible = false
	shield_node = _shape(world.hero_root, func(c: CanvasItem) -> void: Art.shield(c))
	shield_node.visible = false
	shield = false
	streak = 0
	mult = 1
	phase = 0
	world.set_biome(0)
	play_time = 0.0
	speed = 300.0
	score = 0.0
	lives = cfg.lives
	hero_y = 0.0
	hero_vy = 0.0
	on_ground = true
	ducking = false
	stumble_t = 0.0
	invul = 0.0
	super_t = 0.0
	jump_buf = 0.0
	director.reset(cfg.ease, cfg.seed)
	director.practice = (mode == "practice")
	pet.stop()
	new_record = false
	boss_done = false
	ice_t = 0.0
	phase_t = 0.0
	phase_apples = 0
	phase_hits = 0
	Events.run_started.emit(sel)
	if adventure:
		_begin_phase(first_phase)


func _game_over() -> void:
	state = State.OVER
	over_t = 0.0
	challenge.stop()
	story.stop()
	ladrao.stop()
	canhao.stop()
	if voo.flying:   # perdeu voando: volta para o chao
		voo.stop()
		hero_y = 0.0
		on_ground = true
	_set_sprint(false)
	world.storm_on = false
	if adventure:
		Save.add_skill(sel, -0.08)
	var sc := int(score)
	var prev_best := Save.best(sel)
	new_record = Save.add_game(sel, sc, phase + 1)
	over.show_result(sel, sc, new_record, prev_best, phase + 1, Biomes.name_of(world.biome))
	if run_mode == "relay":
		relay_scores[relay_idx] = sc
		var last := relay_idx >= relay.size() - 1
		over.set_hints("Botão A: ver o resultado do revezamento" if last else "Botão A: vez de %s" % Players.name_of(relay[relay_idx + 1]), "Botão B: parar o revezamento")
	elif adventure:
		over.set_hints("Botão A: enfrentar o chefão de novo" if Worlds.is_boss(phase) else "Botão A: tentar de novo", "Botão B ou seta para baixo: trocar")
	else:
		over.set_hints("Botão A: jogar de novo", "Botão B ou seta para baixo: trocar")
	hud.stop()
	pet.stop()
	Events.run_ended.emit({"player": sel, "score": sc, "phase": phase + 1, "new_record": new_record})
	if autotest and not "--keep" in OS.get_cmdline_user_args():
		print("AUTOTEST fim: pontos=", sc, " tempo=", snappedf(play_time, 0.1))
		get_tree().quit()
	if super_t > 0.0:
		super_t = 0.0
	if aura_node != null:
		aura_node.visible = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _go_back() -> void:
	if back_cd > 0.0:
		return
	back_cd = 0.3
	if confirm.is_open:
		confirm.answer(false)
		return
	if state == State.MENU:
		_ask_exit(true)
		return
	if state == State.BOARD and board_from_extras:
		_open_extras()
		return
	if (state == State.PLAY and not demo) or state == State.CLEAR or state == State.DESCENT or (state == State.SCREEN and active_screen == map and map.travelling):
		_ask_exit(false)
		return
	if state == State.SCREEN and (active_screen == map or active_screen == ending):
		_show_menu()
		return
	if state == State.SCREEN and active_screen != null and active_screen != extras and active_screen != info:
		active_screen.close()
		_open_extras()
		return
	_show_menu()


## Pergunta antes de sair: do jogo inteiro (no menu) ou so da corrida.
func _ask_exit(quit_game: bool) -> void:
	confirm_quit = quit_game
	if quit_game:
		confirm.open("Fechar o jogo?", "Tudo já está salvo.", "Ficar", "Fechar o jogo")
	elif run_mode == "practice":
		confirm.open("Sair do treino?", "Você volta para o menu.", "Continuar", "Sair")
	else:
		confirm.open("Sair da corrida?", "As maçãs ficam guardadas, mas os pontos não contam.", "Continuar", "Sair")


func _on_confirm(yes: bool) -> void:
	if not yes:
		return
	if confirm_quit:
		get_tree().quit()
		return
	if run_mode != "practice":
		Progress.bank({"player": sel})
	_show_menu()


## Teste: botoes ao acaso; registra cada mudanca de tela para conferir que nada trava.
func _fuzz(delta: float) -> void:
	fuzz_t -= delta
	var now := "%s fase=%d vidas=%d chefao=%s desafio=%s" % [State.keys()[state], phase + 1, lives, boss._state if boss.active else "-", challenge.kind]
	if now != fuzz_log:
		fuzz_log = now
		print("FUZZ ", now)
	if fuzz_t > 0.0:
		return
	fuzz_t = randf_range(0.12, 0.5)
	for a in ["jump", "duck", "ok"]:
		Input.action_release(a)
	Input.action_press(["jump", "jump", "duck", "ok"][randi() % 4])


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
			_go_back()


# ================================================================== loop

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	t += delta
	back_cd -= delta
	if fuzz:
		_fuzz(delta)
	if confirm.is_open:
		confirm.update()
		return   # jogo congelado enquanto a pergunta esta na tela
	if (state == State.PLAY or state == State.DESCENT) and not demo and Input.is_action_just_pressed("menu"):
		_ask_exit(false)
		return
	if Input.is_action_just_pressed("music"):
		Sound.toggle_music()
	match state:
		State.MENU:
			menu.update(delta, t)
		State.PLAY:
			_update_play(delta)
		State.OVER:
			_update_over(delta)
		State.CLEAR:
			_update_clear(delta)
		State.DESCENT:
			descida.update(delta, autotest or demo)
		State.BOARD:
			_update_board()
		State.SCREEN:
			if active_screen != null:
				active_screen.update(delta)
	if scares.running and state != State.PLAY:
		scares.stop()
		world.dark.set_level(1.0)
	world.update(delta, 0.0 if scares.frozen() else speed * (semaforo.k if state == State.PLAY else 1.0) * (1.25 if ice_t > 0.0 and state == State.PLAY else 1.0))
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_label.text = ""
	_update_particles(delta)
	if shake > 0.0:
		shake = maxf(0.0, shake - delta)
		world.position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake * 22.0
	else:
		world.position = Vector2.ZERO
	world.set_cam(maxf(fuga.cam, story.cam))


# ================================================================ telas extras

func _open_screen(sc) -> void:
	state = State.SCREEN
	menu.close()
	board.close()
	active_screen = sc


func _open_extras() -> void:
	for sc in [relay_setup, wardrobe, album, info]:
		sc.close()
	_open_screen(extras)
	var p := menu.sel
	var quest := Quests.today()
	const PLAY := Color(0.24, 0.66, 0.42)
	const MINE := Color(0.88, 0.40, 0.62)
	const TOOLS := Color(0.30, 0.50, 0.90)
	extras.open("O que vamos fazer?", [
		{"id": "practice", "icon": "treino", "text": "Treino", "col": PLAY, "say": "op_treino", "desc": "Treino: bater não machuca e não vale pontos"},
		{"id": "daily", "icon": "desafio", "text": "Desafio", "col": PLAY, "say": "op_desafio_%d" % Quests.today_index(), "check": Progress.quest_done_today(p),
			"extra": [quest["icon"], quest["goal"]], "desc": "Desafio do dia: %s" % Quests.today_text()},
		{"id": "relay", "icon": "revezar", "text": "Todos juntos", "col": PLAY, "say": "op_revezar", "desc": "Revezamento: cada um corre uma vez e os pontos se somam"},
		{"id": "endless", "icon": "infinita", "text": "Sem fim", "col": PLAY, "say": "op_infinita", "lock": Save.wins(p) <= 0,
			"desc": "Corrida infinita: até onde você chega?" if Save.wins(p) > 0 else "Corrida infinita: vença a aventura para abrir"},
		{"id": "demo", "icon": "demo", "text": "Assistir", "col": TOOLS, "say": "op_demo", "desc": "Assistir: o jogo joga sozinho"},
		{"id": "wardrobe", "icon": "roupa", "text": "Roupas", "col": MINE, "say": "op_roupa", "extra": ["apple", Save.apples(p)], "desc": "Guarda-roupa: troque suas maçãs por fantasias"},
		{"id": "album", "icon": "album", "text": "Figurinhas", "col": MINE, "say": "op_album", "desc": "Figurinhas: veja quais você já ganhou"},
		{"id": "level", "icon": "nivel%d" % Save.level(p), "text": Niveis.NAMES[Save.level(p)], "col": Niveis.COLORS[Save.level(p)], "say": "op_nivel_%d" % Save.level(p),
			"desc": "Nível de %s: %s. Aperte OK para trocar." % [Players.name_of(p), Niveis.NAMES[Save.level(p)]]},
		{"id": "board", "icon": "placar", "text": "Placar", "col": MINE, "say": "op_placar", "desc": "Placar: quem está na frente?"},
		{"id": "music", "icon": "som%d" % Sound.sound_mode(), "text": "Som", "col": TOOLS, "say": "op_som%d" % Sound.sound_mode(), "desc": "Som: %s" % Sound.sound_mode_label()},
		{"id": "quit", "icon": "sair", "text": "Sair", "col": Color(0.80, 0.28, 0.34), "say": "op_sair", "desc": "Fechar o jogo"},
	], extras.sel, p)


func _on_extras_chosen(id: String) -> void:
	sel = menu.sel
	match id:
		"endless":
			if Save.wins(sel) <= 0:
				extras.show_message("Vença a aventura para abrir!", "op_trancada")
				Sound.play("hit")
				return
			extras.close()
			_start_game("endless")
		"practice":
			extras.close()
			_start_game("practice")
		"daily":
			extras.close()
			_start_game("daily")
		"relay":
			_open_relay_setup()
		"wardrobe":
			extras.close()
			active_screen = wardrobe
			wardrobe.open_for(sel)
		"album":
			extras.close()
			active_screen = album
			album.open(sel)
		"board":
			extras.close()
			_open_board()
			board_from_extras = true
		"level":
			Save.set_level(sel, (Save.level(sel) + 1) % 3)
			_open_extras()
			Sound.play("shield")
		"music":
			Sound.cycle_sound_mode()
			_open_extras()
		"demo":
			extras.close()
			_start_demo()
		"quit":
			_ask_exit(true)


func _relay_items() -> Array:
	var out: Array = []
	var n := 0
	for i in Players.count():
		n += 1 if relay_pick[i] else 0
		out.append({"id": "p%d" % i, "photo": i, "text": Players.name_of(i), "col": Players.color_of(i), "check": relay_pick[i], "off": not relay_pick[i],
			"say": "nome_%s" % Players.LIST[i]["prefix"], "desc": "%s vai jogar" % Players.name_of(i) if relay_pick[i] else "%s não vai jogar" % Players.name_of(i)})
	out.append({"id": "go", "icon": "jogar", "text": "Começar", "col": Color(0.16, 0.50, 0.36), "off": n < 2, "say": "op_comecar", "desc": "Cada um corre uma vez e os pontos se somam"})
	return out


func _open_relay_setup() -> void:
	extras.close()
	active_screen = relay_setup
	relay_setup.open("Quem vai jogar?", _relay_items(), 0)


func _on_relay_chosen(id: String) -> void:
	if id == "go":
		var picks: Array = []
		for i in Players.count():
			if relay_pick[i]:
				picks.append(i)
		if picks.size() < 2:
			relay_setup.show_message("Escolha pelo menos 2 jogadores", "op_dois")
			Sound.play("hit")
			return
		relay = picks
		relay_idx = 0
		relay_scores = []
		for _k in picks.size():
			relay_scores.append(0)
		relay_setup.close()
		sel = relay[0]
		_start_game("relay")
		return
	var idx := int(id.substr(1))
	relay_pick[idx] = not relay_pick[idx]
	Sound.play("shield" if relay_pick[idx] else "blip")
	relay_setup.open("Quem vai jogar?", _relay_items(), idx)


func _relay_next() -> void:
	relay_idx += 1
	if relay_idx < relay.size():
		sel = relay[relay_idx]
		_start_game("relay")
	else:
		_relay_finish()


func _relay_finish() -> void:
	var total := 0
	var team: Array = []
	for k in relay.size():
		total += int(relay_scores[k])
		team.append({"player": relay[k], "score": int(relay_scores[k])})
	var rec := total > int(Save.data["relay_best"])
	if rec and Save.enabled:
		Save.data["relay_best"] = total
		Save.save()
	over.visible = false
	hud.visible = false
	pet.stop()
	state = State.SCREEN
	active_screen = info
	info.open_team(team, total, int(Save.data["relay_best"]), rec)
	Events.run_ended.emit({"player": relay[0], "score": total, "phase": 0, "new_record": rec})


func _start_boss() -> void:
	boss_cycle = Worlds.boss_of(phase) if adventure else phase / 5
	boss.hard = Save.level(sel) == 2 and adapt >= 1.15
	boss.regen = Save.level(sel) == 2
	boss.start(boss_cycle, director, cfg.ease < 0.8 or adapt < 0.88)
	challenge.auto = (autotest and not fuzz) or demo
	if autotest and "--boss1" in OS.get_cmdline_user_args():
		boss.hp = 1
	hud.set_boss(boss.hp, boss.max_hp)
	_banner("CHEFÃO: %s!" % Bosses.name_of(boss_cycle), 2.8)
	Events.boss_started.emit(world.biome)


func _on_boss_defeated() -> void:
	hud.set_boss(-1)
	if state != State.PLAY:
		return
	score += float(Bosses.REWARD_SCORE)
	Progress.add_run_apples(Bosses.REWARD_APPLES)
	boss_done = true
	if not adventure:
		director.start_rain(4.0)
	_banner("Chefão derrotado! +%d maçãs" % Bosses.REWARD_APPLES, 2.6)
	_burst(Vector2(900, 420), Color(1, 0.9, 0.3), 24, 420.0)
	Events.boss_defeated.emit()


## Golpe da sequencia acertou: o chefao balanca e a tela treme.
func _on_boss_struck(dir: int) -> void:
	boss.flinch(dir)
	shake = 0.45 if dir == 2 else (0.14 if challenge.kind == "arrows" else 0.06)
	if challenge.kind == "arrows":
		score += 10.0


func _on_boss_damaged(hp: int) -> void:
	hud.set_boss(hp, boss.max_hp)
	score += 40.0
	invul = maxf(invul, 0.9)
	shake = 0.25
	Events.boss_hit.emit(hp)
	_flash(Color(1.0, 0.95, 0.6))
	_burst(boss.position + Vector2(0, -190), Color(1, 0.9, 0.3), 20, 380.0)
	_banner("Acertou o chefão!" if hp > 0 else "Ele ficou tonto!", 1.3)


# =================================================================== aventura

func _open_map() -> void:
	_open_screen(map)
	map.open_pick(sel)
	Sound.play("blip")


func _on_map_go(p: int) -> void:
	map.close()
	if map.travelling:
		state = State.PLAY
		active_screen = null
		hud.visible = true
		world.shadow.visible = true
		_begin_phase(p)
	else:
		_start_game("normal", p)


## Descida maluca no meio da fase: a corrida para, a ladeira toma a tela e depois a fase continua.
func _start_descent() -> void:
	state = State.DESCENT
	hud.visible = false
	world.visible = false
	descida.start(Modes.DESCENT[phase], sel, cfg.ease, adapt)
	descida.set_status(lives, shield)
	Sound._on_biome(descida._th["biome"])


## Bateu na descida: perde macas (que voltam a frente) e, sem escudo, uma vida. A primeira batida dos menores e de graca.
func _on_descent_hit() -> void:
	streak = 0
	phase_hits += 1
	_set_mult(1)
	var before := int(Progress.run.get("apples", 0))
	_lose_apples()
	descida.scatter(before - int(Progress.run.get("apples", 0)))
	if shield:
		shield = false
		Events.shield_broken.emit()
	elif cfg.ease < 0.8 and descida.hits == 1:
		pass
	elif not (autotest and "--immortal" in OS.get_cmdline_user_args()):
		lives -= 1
		Events.hit_taken.emit(lives)
	descida.set_status(lives, shield)
	if lives <= 0:
		_leave_descent()
		_game_over()


func _leave_descent() -> void:
	descida.close()
	world.visible = true
	hud.visible = true
	Sound._on_biome(world.biome)


func _on_descent_end(clean: bool) -> void:
	state = State.PLAY
	_leave_descent()
	mid_st = 2
	director.clear()
	invul = maxf(invul, 1.5)
	on_ground = true
	hero_y = 0.0
	hero_vy = 0.0
	if clean:
		shield = true
		Events.shield_collected.emit()
	director.hold = false
	story.leave(Modes.DESCENT[phase])
	if autotest:
		print("AUTOTEST descida fase ", phase + 1, " macas=", descida.score, " batidas=", descida.hits, " vidas=", lives)


func _stop_modes() -> void:
	mid_st = 0
	late_done = false
	voo.stop()
	fuga.stop()
	story.stop()
	ladrao.stop()
	canhao.stop()
	semaforo.stop()
	surpresa.reset()
	postcard.visible = false


## Voo ou fuga no meio da fase.
func _start_mid(kind: String = Modes.MID[phase]) -> void:
	mid_st = 1
	director.rush = false
	world.snow.gust_on = false
	director.hold = true
	_monster = ""
	var what := ""
	if kind == "descida":
		what = Modes.DESCENT[phase]
	elif kind == "ladrao":
		_monster = Modes.THIEF[world.biome]
		what = _monster
	elif kind == "canhao":
		what = "canhao_agua" if world.biome == Biomes.TEMPLE else "canhao_bolas"
	elif kind == "fuga":
		match world.biome:
			2:
				_monster = "bola"
			Biomes.MANSION:
				_monster = "mansao"
				world.dark.set_level(0.2)
			Biomes.DINOS:
				_monster = "rex"
			Biomes.CITY:
				_monster = "tv"
				world.other.king.visible = false   # agora ele esta atras do heroi
			_:
				_monster = Bosses.IDS[Bosses.idx(Worlds.boss_of(phase))] if phase >= Worlds.CITIES else ("fera" if world.biome == 5 else "robo")
		what = _monster
	story.arrive(kind, what)


## A historia terminou de chegar: agora o modo comeca de verdade.
func _launch_mid(kind: String) -> void:
	if state != State.PLAY:
		return
	director.hold = false
	if kind == "descida":
		_flash(Color(1, 1, 1))
		_start_descent()
		return
	var secs := Modes.length(kind, cfg.ease)
	if kind == "ladrao":
		ladrao.start(secs, cfg.ease, adapt, _monster)
		hud.toast("Pule os obstáculos para alcançar!", 3.0)
		return
	if kind == "canhao":
		director.hold = true
		canhao.start(secs, cfg.ease, world.biome == Biomes.TEMPLE)
		hud.toast("Aperte OK para atirar!" if cfg.ease < 0.8 else "Cima e baixo miram. OK atira!", 4.0)
		return
	if kind == "voo":
		voo.start(secs, cfg.ease, adapt, Avatars.can_ride(sel), Avatars.ride_hands(sel) * Players.hero_scale(sel) if Avatars.can_ride(sel) else Vector2.ZERO)
		voo.board()
		hud.toast("Segure para cima: sobe. Solte: desce!", 3.5)
		return
	fuga.start(secs, cfg.ease, adapt, _monster)
	fuga.dist = (HERO_X - 110.0 - Story.WAKE_X) / (HERO_X - 110.0 + 170.0)
	fuga.cam = story.cam
	story.cam = 0.0
	shake = 0.4
	hud.toast("Não tropece: ele está atrás de você!", 3.2)


func _on_thief_end(got: bool) -> void:
	mid_st = 2
	if state != State.PLAY:
		return
	if got:
		score += 200.0
		Progress.add_run_apples(30)
		_banner("Pegamos! +30 maçãs", 2.0)
		Sound.say_now("hist_pegou")
		_burst(Vector2(520, 460), Color(1.0, 0.35, 0.3), 30, 420.0)
	else:
		_banner("Ele escapou!", 1.8)
		Sound.say_now("hist_fugiu")
		if run_mode != "practice":
			_hit()
	if autotest:
		print("AUTOTEST ladrao fase ", phase + 1, " pegou=", got)


func _on_popped(pos: Vector2) -> void:
	score += 40.0
	Progress.add_run_apples(2)
	Sound.play("combo")
	_burst(pos, Color(1.0, 0.9, 0.4), 14, 320.0)


func _on_cannon_end(hits: int, total: int) -> void:
	mid_st = 2
	director.hold = false
	_banner("Você acertou %d!" % hits, 2.0)
	Sound.say_now("hist_acertou")
	if autotest:
		print("AUTOTEST canhao fase ", phase + 1, " acertos=", hits, "/", total)


func _on_ring(pos: Vector2) -> void:
	score += 30.0
	Sound.play("combo")
	_burst(pos, Color(1.0, 0.9, 0.4), 12, 300.0)


func _on_voo_end(perfect: bool) -> void:
	mid_st = 2
	invul = maxf(invul, 0.8)
	on_ground = true
	hero_y = 0.0
	hero_vy = 0.0
	_banner("Chegamos!", 1.6)
	Sound.say_now("hist_pouso")
	if autotest:
		print("AUTOTEST voo fase ", phase + 1, " argolas=", voo.rings, "/", voo.total)
	if perfect:
		score += 100.0
		_banner("Voo perfeito!", 1.6)
		if not shield:
			shield = true
			Events.shield_collected.emit()


func _on_caught() -> void:
	shake = 0.5
	_hit()
	if state == State.PLAY:
		_banner("Ele te pegou! Corre!", 1.4)


func _on_fuga_end() -> void:
	mid_st = 2
	shake = 0.4
	score += 100.0
	if world.biome == Biomes.MANSION:
		world.dark.set_level(1.0)
	if world.other.on:
		world.other.king.visible = true
	_banner("Você escapou!", 1.6)
	Sound.say_now("hist_escapou")
	_burst(Vector2(HERO_X - 150.0, 430), Color(1.0, 0.9, 0.4), 20, 380.0)
	if autotest:
		print("AUTOTEST fuga fase ", phase + 1, " distancia=", snappedf(fuga.dist, 0.01))


## Comeca uma fase da aventura (a corrida, os pontos e as vidas continuam os mesmos).
func _begin_phase(p: int) -> void:
	phase = p
	phase_t = 0.0
	phase_apples = 0
	phase_hits = 0
	boss_done = false
	boss_cycle = -1
	play_time = float(p) * PHASE_TIME
	phase_len = Worlds.length(p, cfg.ease)
	director.rush = false
	ice_t = 0.0
	hero_y = 0.0
	hero_vy = 0.0
	on_ground = true
	jump_buf = 0.0
	speed = 300.0
	scares.stop()
	var b := Worlds.biome_of(p)
	var wn := Worlds.world_of(p)
	world.set_biome(b)
	world.cycle = float(Worlds.CYCLE[wn])
	director.clear()
	director.hold = false
	finish_node.visible = false
	portal.visible = false
	portal_st = 0
	_stop_modes()
	if b == Biomes.CITY:
		portal.texture = load("res://cenarios/portal.png")
	hud.set_phase_text("Fase %d de %d: %s" % [p + 1, Worlds.TOTAL, Biomes.name_of(b)])
	hud.start_track(Worlds.is_boss(p))
	hud.set_boss(-1)
	var nm := Biomes.name_of(b)
	_banner(("Fase %d: %s!" % [p + 1, nm]) if nm.length() <= 16 else nm + "!", 2.2)   # nome comprido vai sozinho, para caber na TV
	hud.toast(Worlds.NEWS[b], 3.2)
	if p == Worlds.CITIES:
		Sound.say_now("hist_cartoes")
	mv.reset()
	mv.world = maxi(wn, Save.worlds_open(sel) - 1)
	director.moves = mv.moves()
	director.forced.clear()
	lesson_t = 3.0 if p == Worlds.first_of(wn) and not mv.lesson(wn).is_empty() else 0.0
	if p != Worlds.first_of(wn):
		director.start_rain(3.0)
	Events.phase_changed.emit(p, b)


func _set_sprint(on: bool) -> void:
	if on == sprinting:
		return
	sprinting = on
	Events.final_stretch.emit(on)


## Desafio atual: nivel da pessoa vezes o ajuste automatico (que so vale na aventura).
func _challenge() -> float:
	return clampf(cfg.level * (Save.skill(sel) if adventure else 1.0), 0.8, MAX_ADAPT)


## Ondas: trechos no meio da fase com os desafios bem mais juntos (uma no 1o mundo, duas nos outros).
func _update_rush(p: float, bossy: bool) -> void:
	var on := not bossy and ((p > 0.32 and p < 0.48) or (Worlds.world_of(phase) > 0 and p > 0.62 and p < 0.76))
	if phase >= Worlds.CITIES:   # tres trechos, cada um com uma onda maior
		on = (p > 0.22 and p < 0.32) or (p > 0.52 and p < 0.68) or (p > 0.82 and p < 0.97)
	if on and not director.rush:
		_banner("Onda de desafios!", 1.4)
		Sound.play("whistle")
	director.rush = on


## Relogio da fase: tempestade, reta final, chefao e linha de chegada.
func _update_phase(delta: float, sp: float) -> void:
	var bossy := Worlds.is_boss(phase)
	var length := phase_len
	if mid_st == 1:   # o relogio da fase espera o modo terminar
		hud.update_track(phase_t / length, phase_apples, Worlds.apple_goal(phase, cfg.ease), phase_hits == 0)
		return
	phase_t = minf(phase_t + delta * semaforo.k, length)
	if semaforo.busy():
		hud.update_track(phase_t / length, phase_apples, Worlds.apple_goal(phase, cfg.ease), phase_hits == 0)
		return
	if adventure and phase < Worlds.PER_WORLD and not surpresa.done and mid_st != 1 and not boss.active and not director.raining() and not voo.riding() and not canhao.active and not ladrao.active and not fuga.active:
		if phase_t > (3.0 if bossy else length * 0.22) and phase_t < length - (10.0 if bossy else 20.0):
			surpresa.start(world.biome, mv.level)
	if mid_st == 0 and not surpresa.busy() and Modes.MID.has(phase) and phase_t > length * (Modes.AT_CITY if world.biome == Biomes.CITY else Modes.AT) and not portal.visible and portal_st != 1 and not director.raining():
		_start_mid()
		return
	if mid_st == 2 and not surpresa.busy() and not late_done and Modes.LATE.has(phase) and phase_t > length * Modes.LATE_AT and not fuga.active and not director.raining():
		late_done = true
		_start_mid(Modes.LATE[phase])
		return
	world.storm_on = world.biome == 1 and fmod(phase_t, 18.0) > 7.0 and fmod(phase_t, 18.0) < 14.0
	if world.biome == Biomes.WINTER:
		var gust := fmod(phase_t, 15.0) > 7.0 and fmod(phase_t, 15.0) < 12.0 and phase_t < length - 3.0
		if gust and not world.snow.gust_on:
			Sound.play("vento")
		world.snow.gust_on = gust
	if world.biome == Biomes.CITY:
		_update_portal(delta, sp, length)
	if not bossy and phase_t >= length - SPRINT_TIME and not sprinting and not finish_node.visible:
		_set_sprint(true)
		_banner("Reta final!", 1.4)
	_update_rush(phase_t / length, bossy)
	hud.update_track(phase_t / length, phase_apples, Worlds.apple_goal(phase, cfg.ease), phase_hits == 0)
	if phase_hits >= 2 and lives <= 1:
		director.help_heart()
	if phase_t < length or surpresa.busy():
		return
	director.hold = true
	if bossy and not boss_done:
		if not boss.active and boss_cycle != Worlds.boss_of(phase) and director.obstacles.is_empty():
			_start_boss()
		return
	if boss.active:
		return
	if not finish_node.visible:
		var fx := 1440.0 + sp * 0.4
		for o in director.obstacles:
			fx = maxf(fx, o.x + o.hw + sp * 1.0)
		finish_node.position = Vector2(fx, GROUND_Y)
		finish_node.visible = true
	else:
		finish_node.position.x -= sp * delta
		if finish_node.position.x <= HERO_X:
			_phase_clear()


## Portal da Cidade do Outro Lado: vem sozinho pela rua, com espaco livre antes e depois, e sempre se atravessa.
func _update_portal(delta: float, sp: float, length: float) -> void:
	if portal_st == 0 and phase_t > length * 0.5:
		portal_st = 1
		director.hold = true
		var px := 1500.0
		for o in director.obstacles:
			px = maxf(px, o.x + o.hw + sp * 0.9)
		portal.position = Vector2(px, GROUND_Y + 16.0 - portal.texture.get_height() * 0.5)
		portal.visible = true
		_banner("Olha o portal!", 1.4)
	elif portal.visible:
		portal.position.x -= sp * delta
		var k := 1.0 + 0.03 * sin(t * 6.0)
		portal.scale = Vector2(k, 2.0 - k)
		if portal_st == 1 and portal.position.x <= HERO_X:
			portal_st = 2
			director.hold = false
			world.cross_portal()
			Sound.play("portal")
			Sound.warp(true)
			_flash(Color(0.75, 1.0, 0.45))
			_burst(Vector2(HERO_X, 440), Color(1.0, 0.45, 0.85), 24, 420.0)
			_banner("O Outro Lado!", 1.8)
			hud.toast("O Rei Chuvisco ruge e puxa você!", 3.0)
		if portal.position.x < -300.0:
			portal.visible = false


func _phase_clear() -> void:
	state = State.CLEAR
	clear_t = 0.0
	_set_sprint(false)
	world.storm_on = false
	var goal := Worlds.apple_goal(phase, cfg.ease)
	var bits := 1 + (2 if phase_apples >= goal else 0) + (4 if phase_hits == 0 else 0)
	Save.add_medal(sel, phase, Save.level(sel))
	Save.add_phase_stars(sel, phase, bits)
	score += 100.0
	var wd := Worlds.world_of(phase)
	if phase == Worlds.last_of(wd):
		Save.open_world(sel, wd + 1)
	# ajuste automatico: sem bater fica um pouco mais dificil; batendo muito, mais facil
	if phase_hits == 0:
		Save.add_skill(sel, 0.08)
	elif phase_hits == 1:
		Save.add_skill(sel, 0.03)
	elif phase_hits >= 3:
		Save.add_skill(sel, -0.06)
	adapt = _challenge()
	if lives < MAX_LIVES:
		lives += 1
	Save.save()
	card.open("Fase %d completa!" % (phase + 1), bits, phase_apples, goal)
	if phase >= Worlds.CITIES:   # o cartao-postal que o guaxinim levou volta para casa
		var city: String = ["centro", "paulista", "salvador", "paris", "roma"][phase - Worlds.CITIES]
		postcard.texture = load("res://cenarios/postal_%s.png" % city)
		postcard.visible = true
		Sound.say_now("hist_postal")
	_burst(Vector2(HERO_X, 420), Color(1, 0.9, 0.3), 24, 420.0)
	Events.phase_cleared.emit(phase)
	if autotest:
		print("AUTOTEST fase ", phase + 1, " ok batidas=", phase_hits, " macas=", phase_apples, "/", goal, " vel=", int(speed), " ajuste=", snappedf(adapt, 0.01))


func _update_clear(delta: float) -> void:
	clear_t += delta
	speed = move_toward(speed, 320.0, 400.0 * delta)
	finish_node.position.x -= speed * delta
	_hero_physics(delta)
	director.update(delta, speed, {"rect": _hero_rect(), "center": _hero_center(), "collide": false, "smash": false, "playing": false})
	_animate_hero(delta, speed)
	hud.tick(delta)
	card.update(delta)
	if clear_t < 3.6 and not (clear_t > 1.8 and Input.is_action_just_pressed("jump")):
		return
	card.close()
	postcard.visible = false
	if super_t > 0.0:
		super_t = 0.0
		Events.star_ended.emit()
	if phase + 1 >= Worlds.TOTAL:
		_win_game()
		return
	_open_screen(map)
	hud.visible = false
	world.shadow.visible = false
	map.open_travel(sel, phase, phase + 1)


func _win_game() -> void:
	var first := Save.wins(sel) == 0
	Save.player(sel)["wins"] = Save.wins(sel) + 1
	Events.game_won.emit(sel)
	var sc := int(score)
	new_record = Save.add_game(sel, sc, phase + 1)
	Events.run_ended.emit({"player": sel, "score": sc, "phase": phase + 1, "new_record": new_record, "won": true})
	pet.stop()
	hud.visible = false
	world.shadow.visible = false
	_open_screen(ending)
	ending.open(sel, sc, Save.total_stars(sel), Worlds.TOTAL * 3, first)
	if autotest:
		print("AUTOTEST venceu o jogo: pontos=", sc, " estrelas=", Save.total_stars(sel))
		if "--immortal" in OS.get_cmdline_user_args():
			get_tree().quit()


## Gelo e gelatina: nao machucam, mudam o movimento do heroi.
func _on_zone(o) -> void:
	if state != State.PLAY:
		return
	if o.zone == "ice" and on_ground:
		if ice_t <= 0.0:
			Sound.play("zip")
		ice_t = 0.25
	elif o.zone == "jelly" and not o.used and hero_vy >= 0.0:
		o.used = true
		hero_vy = -1296.0
		on_ground = false
		ducking = false
		Sound.play("jump")
		Sound.play("zip")
		_burst(Vector2(HERO_X, GROUND_Y - 30.0), Color(0.6, 1.0, 0.6), 10, 260.0)


## Pulo duplo, planar, pisao e arrancada.
func _tricks() -> void:
	var free: bool = not (voo.flying or story.holds_hero() or surpresa.floating() or canhao.active or boss.active)
	mv.gliding = false
	if not free:
		return
	if not on_ground:
		if Input.is_action_just_pressed("jump") and mv.has("duplo") and not mv.air_used and (hero_y < -45.0 or hero_vy < 0.0):
			mv.air_used = true
			mv.pounding = false
			mv.spin_t = 0.3
			hero_vy = JUMP_V * 0.82
			jump_buf = 0.0
			Sound.play("jump")
			mv.bit("fx_nuvem", Vector2(HERO_X, GROUND_Y + hero_y), 0.35, true, 1.2, 0.8)
		if Input.is_action_just_pressed("duck") and mv.has("pisao") and hero_y < -55.0 and not mv.pounding:
			mv.pounding = true
			hero_vy = 1900.0
			Sound.play("zip")
		mv.gliding = mv.has("planar") and Input.is_action_pressed("jump") and hero_vy > 0.0 and not mv.pounding
	if Input.is_action_just_pressed("right") and mv.has("arranca") and mv.dash_cd <= 0.0:
		mv.start_dash()
		ducking = false
		invul = maxf(invul, Movimentos.DASH_TIME + 0.25)
		Sound.play("zip")
		Sound.play("whistle")
		Sound.Tremor.buzz(20, 60, 220)
		mv.bit("fx_rastro", Vector2(HERO_X - 90.0, GROUND_Y + hero_y - 70.0), 0.45, false)


## Aula: a galinha mostra o movimento e os proximos obstaculos pedem por ele.
func _teach() -> void:
	var l: Array = mv.lesson(Worlds.world_of(phase))
	if l.is_empty():
		return
	mv.show_hen(l[3])
	Sound.say_now(l[1])
	_banner(l[2], 3.2)
	var pat: String = {"duplo": "vao", "pisao": "caixote", "arranca": "parede"}.get(l[0], "")
	if pat != "":
		director.forced = [pat, pat]


func _on_broke(o) -> void:
	if state != State.PLAY:
		return
	var h: float = o.ht
	mv.bit("%s_quebra" % o.kind, Vector2(o.x, GROUND_Y - h * 0.5), 0.5, true, 0.5)
	score += 40.0
	Progress.add_run_apples(2)
	shake = 0.25
	Sound.play("combo")
	_burst(Vector2(o.x, GROUND_Y - h * 0.5), Color(1.0, 0.85, 0.4), 16, 380.0)
	Events.obstacle_smashed.emit()


## No Espaco e no Reino Magico a gravidade e menor (menos durante o chefao, para a luta ser igual em todos os mundos).
func _low_gravity() -> bool:
	return adventure and (world.biome == 4 or world.biome == 8 or world.biome == Biomes.SEA) and not boss.active and boss_cycle < 0


func _hero_physics(delta: float) -> void:
	if on_ground:
		return
	var g := GRAVITY * (0.72 if _low_gravity() else 1.0)
	if Input.is_action_pressed("duck") and state == State.PLAY:
		g *= 1.6
	hero_vy += g * delta
	if mv.gliding:
		hero_vy = minf(hero_vy, Movimentos.GLIDE_FALL)
	if mv.dashing():
		hero_vy = 0.0   # a arrancada vai reta
	hero_y += hero_vy * delta
	if hero_y >= 0.0:
		hero_y = 0.0
		hero_vy = 0.0
		on_ground = true
		_burst(Vector2(HERO_X - 10.0, GROUND_Y), Color(0.9, 0.8, 0.6), 6, 160.0)
		Events.hero_landed.emit()
		if mv.pounding:
			shake = 0.3
			Sound.play("hit")
			mv.bit("fx_impacto", Vector2(HERO_X, GROUND_Y - 24.0), 0.45, true, 0.9)
		mv.landed()


func _toast(txt: String) -> void:
	toast_label.text = txt
	toast_t = 3.2


func _on_sticker(id: String, player: int) -> void:
	for a in Achievements.LIST:
		if a["id"] == id:
			_toast("Nova figurinha de %s: %s!" % [Players.name_of(player), a["name"]])
			return


func _open_board() -> void:
	state = State.BOARD
	board_from_extras = false
	menu.close()
	board.open()


func _update_board() -> void:
	if board.update(get_process_delta_time()):
		if board_from_extras:
			_open_extras()
		else:
			_show_menu()


func _update_over(delta: float) -> void:
	over_t += delta
	if demo and over_t > 1.5:
		_start_demo()
		return
	speed = move_toward(speed, 0.0, 500.0 * delta)
	_animate_hero(delta, 0.0)
	if over_t > 0.8:
		if run_mode == "relay":
			if Input.is_action_just_pressed("jump"):
				_relay_next()
			elif Input.is_action_just_pressed("duck"):
				_show_menu()
		elif Input.is_action_just_pressed("jump"):
			# aventura: volta ao comeco do mundo, ou direto a fase do chefao
			var again := Worlds.checkpoint(phase)
			_start_game(last_mode, again if adventure else 0)
		elif Input.is_action_just_pressed("duck"):
			_show_menu()


# ============================================================ jogo (corrida)

func _hero_center() -> Vector2:
	return Vector2(HERO_X, GROUND_Y + hero_y - (55.0 if ducking else 80.0))


func _hero_rect() -> Rect2:
	var k: float = cfg.hit_scale
	var h := ((96.0 if mounted else 108.0) if ducking else 150.0) - (1.0 - k) * 36.0
	var bottom := GROUND_Y + hero_y
	var w := (84.0 if mounted else 56.0) * k
	return Rect2(HERO_X - w / 2.0, bottom - h, w + mv.dash_dx(), h)


func _autopilot() -> void:
	if voo.flying:
		Input.action_release("duck")
		if voo.y + voo._vy * 0.16 > voo.goal_y + 6.0:
			Input.action_press("jump")
		else:
			Input.action_release("jump")
		return
	Input.action_release("right")
	var jump := false
	var duck := false
	for o in director.obstacles:
		if o.dead or o.x < HERO_X - 60.0 or o.high or o.zone != "":
			continue
		var d: float = o.x - HERO_X
		var closing: float = speed + o.vx_extra
		if o.fly and not o.low:
			if d < closing * 0.6 and d > -80.0:
				duck = true
		elif o.kind.begins_with("parede"):
			if d < closing * 0.25 and d > 0.0:
				Input.action_press("right")
		elif d < closing * 0.40 and d > 0.0 and on_ground:
			jump = true
		break
	if jump:
		Input.action_press("jump")
	else:
		Input.action_release("jump")
	if duck:
		Input.action_press("duck")
	else:
		Input.action_release("duck")


## Teste: repete os quatro movimentos em sequencia, para fotografar (--tricks).
func _trick_show() -> void:
	var k := fmod(t, 6.0)
	for a in ["jump", "duck", "right"]:
		var on := false
		match a:
			"jump":
				on = k < 0.25 or (k > 0.45 and k < 2.2) or (k > 2.8 and k < 3.05)
			"duck":
				on = k > 3.25 and k < 3.5
			"right":
				on = k > 4.6 and k < 4.75
		if on:
			Input.action_press(a)
		else:
			Input.action_release(a)


func _update_play(delta: float) -> void:
	voo.tick(delta, speed * (1.3 if super_t > 0.0 else 1.0), state == State.PLAY, Input.is_action_pressed("jump"), Input.is_action_pressed("duck"))
	fuga.tick(delta, speed * (1.3 if super_t > 0.0 else 1.0))
	story.tick(delta, speed * (1.3 if super_t > 0.0 else 1.0))
	ladrao.tick(delta, speed)
	canhao.tick(delta, autotest or demo)
	if Avatars.expedition != (world.biome == Biomes.TEMPLE):
		Avatars.expedition = world.biome == Biomes.TEMPLE
		Avatars.apply_costumes(hero, sel)
	if state != State.PLAY:
		return
	if world.biome == Biomes.MANSION and mid_st == 1:
		world.dark.follow(Vector2(HERO_X, GROUND_Y - 80.0 + hero_y * 0.8))
	elif world.biome == Biomes.MANSION:
		if not scares.running:
			scares.start(phase_len if adventure else PHASE_TIME)
		world.dark.follow(Vector2(HERO_X, GROUND_Y - 80.0 + hero_y * 0.8))
		if scares.update(delta, world.dark):
			shake = 0.5
			invul = maxf(invul, 1.6)   # tempo para se recuperar do susto
		if scares.frozen():
			return
	elif scares.running:
		scares.stop()
	if autotest and "--tricks" in OS.get_cmdline_user_args():
		_trick_show()
	elif (autotest and not fuzz) or demo:
		_autopilot()
	if not adventure:
		play_time += delta
	elif phase_t < phase_len and mid_st != 1:
		play_time += delta * (BOSS_AT if Worlds.is_boss(phase) else PHASE_TIME) / phase_len
	dtime = play_time * cfg.ease
	dphase = int(dtime / PHASE_TIME)
	if not adventure:
		_check_phase()
	if not adventure and not boss.active and boss_cycle != phase / 5 and phase % 5 == 4 and play_time - float(phase) * PHASE_TIME >= 14.0 and not director.raining():
		_start_boss()
	# sobe rapido ate ~150 s e depois continua subindo devagar ate o fim da aventura
	var target: float = (380.0 + minf(dtime, 150.0) * 2.9 + clampf(dtime - 150.0, 0.0, 270.0) * 0.35) * cfg.speed_mult * lerpf(1.0, minf(adapt, 1.35), 0.6)
	if sprinting:
		target *= 1.12
	if adventure and world.biome >= Biomes.CENTRO and cfg.ease >= 0.8:
		target *= 1.2   # as cidades sao bem mais rapidas
	target *= 1.0 - 0.22 * world.snow.gust   # vento contra na nevasca
	target *= 1.0 + 0.10 * world.other.roar * (0.5 if cfg.ease < 0.8 else 1.0)   # o Rei Chuvisco puxa
	speed = move_toward(speed, target, 160.0 * delta)
	ice_t -= delta
	var city := adventure and world.biome >= Biomes.CENTRO
	var sp := speed * (1.3 if super_t > 0.0 else 1.0) * (1.25 if ice_t > 0.0 else 1.0)
	if city:
		var allow: bool = mid_st != 1 and not boss.active and not director.raining() and not director.hold and phase_t > 6.0 and phase_t < phase_len - 9.0
		semaforo.tick(delta, sp, cfg.ease, allow, ducking or ((autotest and not fuzz) or demo))
		sp *= semaforo.k
	if boss.active:
		challenge.update(delta, sp)
	score += sp * delta * 0.03
	if play_time > 7.0:
		hud.hide_tip()

	# entrada
	if Input.is_action_just_pressed("jump"):
		jump_buf = 0.0 if challenge.eats_jump() else 0.14
	jump_buf -= delta
	if voo.flying:   # no foguete quem manda na altura e o voo
		hero_y = voo.y
		hero_vy = 0.0
		on_ground = false
		jump_buf = 0.0
		if randf() < delta * 45.0:
			var fp := _grab_particle()
			fp.node.position = Vector2(HERO_X - 105.0, GROUND_Y + hero_y + 14.0 + randf_range(-8.0, 8.0))
			fp.node.modulate = Color(1.0, randf_range(0.45, 0.9), 0.2)
			fp.node.scale = Vector2.ONE * randf_range(0.8, 1.5)
			fp.vel = Vector2(randf_range(-420.0, -260.0), randf_range(-50.0, 50.0))
			fp.life = 0.4
			fp.max_life = 0.4
			fp.grav = 0.0
	if story.holds_hero():   # subindo ou descendo do veiculo
		hero_y = story.hero_y
		hero_vy = 0.0
		on_ground = hero_y > -1.0
		jump_buf = 0.0
	if canhao.active:   # mirando: cima e baixo sao do canhao
		hero_y = 0.0
		hero_vy = 0.0
		on_ground = true
		jump_buf = 0.0
	ducking = on_ground and Input.is_action_pressed("duck") and not story.holds_hero() and not canhao.active
	_tricks()
	if jump_buf > 0.0 and on_ground:
		hero_vy = JUMP_V * (1.12 if mounted else 1.0) * (0.9 if _low_gravity() else 1.0)
		on_ground = false
		jump_buf = 0.0
		ducking = false
		Events.hero_jumped.emit()
		_burst(Vector2(HERO_X - 10.0, GROUND_Y), Color(0.9, 0.8, 0.6), 5, 140.0)

	# rasteira contra o chefao logo depois de um salto: desce rapido para acontecer no chao
	if boss.active and not on_ground and challenge.hero_move().get("pose", "") == "baixo":
		hero_vy = maxf(hero_vy, 2600.0)

	surpresa.tick(delta, sp, _hero_rect(), (autotest and not fuzz) or demo)
	mv.tick(delta, sp, t)
	if lesson_t > 0.0 and not surpresa.busy():
		lesson_t -= delta
		if lesson_t <= 0.0:
			_teach()
	if surpresa.floating():
		hero_y = move_toward(hero_y, surpresa.float_y(), 620.0 * delta)
		hero_vy = 0.0
		on_ground = false
		jump_buf = 0.0
		ducking = false

	if surpresa.busy() and surpresa.on():
		mv.landed()
	if mv.dashing():
		sp *= 1.6

	# fisica do heroi
	if not voo.flying and not story.holds_hero() and not surpresa.floating():
		_hero_physics(delta)

	# poderes e invulnerabilidade
	if invul > 0.0:
		invul -= delta
	if super_t > 0.0:
		super_t -= delta
		if super_t <= 0.0:
			invul = 1.0
			aura_node.visible = false
			Events.star_ended.emit()
		else:
			var hc := _hero_center()
			var p := _grab_particle()
			p.node.position = hc + Vector2(-26.0, randf_range(-20.0, 20.0))
			p.node.modulate = Color.from_hsv(fmod(t * 1.7 + randf() * 0.2, 1.0), 0.75, 1.0)
			p.node.scale = Vector2.ONE * randf_range(0.7, 1.4)
			p.vel = Vector2(-260.0, randf_range(-70.0, 70.0))
			p.life = 0.5
			p.max_life = 0.5
			p.grav = 0.0

	if lives == 1 and state == State.PLAY:
		beat_t -= delta
		if beat_t <= 0.0:
			beat_t = 0.9
			Events.low_life_beat.emit()
	director.time = t
	director.dphase = dphase
	director.dtime = dtime
	director.biome = world.biome
	director.lives = lives
	director.wld = Worlds.world_of(phase)
	director.adapt = adapt
	director.air_k = 1.25 if _low_gravity() else 1.0
	director.shield = shield
	var run_apples := int(Progress.run.get("apples", 0))
	director.want_pet = pet_avail and not pet_on and run_apples >= PET_MIN_APPLES
	director.want_mount = mount_avail and not mounted and run_apples >= MOUNT_MIN_APPLES
	var hero_info := {
		"rect": _hero_rect(),
		"center": _hero_center(),
		"collide": cfg.collisions and state == State.PLAY and (invul <= 0.0 or super_t > 0.0 or surpresa.on()) and not mv.dashing(),
		"break": (["parede_gelo", "parede_biscoito", "caixote"] if mv.dashing() else (["caixote"] if mv.pounding else [])),
		"smash": super_t > 0.0 or surpresa.on(),
		"playing": state == State.PLAY,
	}
	if boss.active:
		boss.update(delta, sp)
	if pet_on:
		pet.update(delta, hero_y, sp, t)
		hero_info["pet_center"] = pet.center()
	director.update(delta, sp, hero_info)
	_animate_hero(delta, sp)
	if adventure:
		_update_phase(delta, sp)
		if state != State.PLAY:
			return
	hud.update_stats(lives, score, mult, (super_t / super_len) if super_t > 0.0 else 0.0, t, int(Progress.run.get("apples", 0)))
	if run_mode == "daily":
		goal_t -= delta
		if goal_t <= 0.0:
			goal_t = 0.3
			var q: Dictionary = Quests.today()
			hud.set_goal("Desafio: %s  (%d/%d)%s" % [Quests.today_text(), Progress.quest_progress(), int(q["goal"]), "  FEITO!" if Progress.quest_done_today(sel) else ""])

	hud.tick(delta)


func _animate_hero(delta: float, sp: float) -> void:
	if hero.is_empty():
		return
	var rt: Node2D = hero["root"]
	var hs: float = Players.hero_scale(sel)
	var sup := 1.22 if super_t > 0.0 else 1.0
	run_t += delta * (6.0 + sp / 60.0)
	rt.scale = rt.scale.lerp(Vector2(hs * sup, hs * sup) * surpresa.squash(), minf(1.0, 15.0 * delta))
	rt.position = Vector2(HERO_X + story.hero_dx, GROUND_Y + hero_y)
	var pose := "stand"
	if state == State.OVER:
		pose = "stand"
	elif stumble_t > 0.0:
		stumble_t -= delta
		pose = "slide"
	elif mv.dashing():
		pose = "arranca"
	elif not on_ground and mv.pounding:
		pose = "pisao"
	elif not on_ground and mv.gliding:
		pose = "planar"
	elif not on_ground and mv.air_used and hero_vy < 250.0:
		pose = "bola" if mv.spin_t > 0.0 else "estica"
	elif not on_ground:
		pose = "jump"
	elif ducking:
		pose = "duck"
	else:
		pose = "run%d" % (int(run_t * 0.9) % Avatars.RUN_N)
	var act := challenge.hero_move() if boss.active else {}
	if not act.is_empty():
		pose = act["pose"] if not mounted else {"cima": "jump", "baixo": "duck", "poder": "jump"}.get(act["pose"], act["pose"])
		pose = Avatars.move_pose(sel, pose)
	if pose in Avatars.TRICKS and (mounted or not Avatars.has_pose(sel, pose)):
		pose = "jump"
	var riding: bool = voo.riding() and act.is_empty()
	if riding:
		pose = "foguete"
	elif mounted:
		match pose:
			"stand":
				pose = "mstand"
			"slide":
				pose = "mhit"
			"jump":
				pose = "mjump"
			"duck":
				pose = "mduck"
			_:
				pose = "m%d" % (int(run_t * 1.2) % Avatars.MOUNT_N)
	Avatars.set_pose(hero, pose, sel)
	rt.rotation = 0.0
	rt.position.x += mv.dash_dx()
	if pose == "bola":
		var mid_b := Vector2(0, -80.0 * hs)
		rt.rotation = (0.3 - mv.spin_t) / 0.3 * TAU
		rt.position += mid_b - mid_b.rotated(rt.rotation)
	if riding:
		rt.position = voo.seat()
		rt.rotation = voo.lean()
	if not act.is_empty():
		# gira em volta da barriga, nao dos pes
		var mid := Vector2(0, -85.0)
		rt.rotation = act["rot"]
		rt.position += act["off"] + mid - mid.rotated(act["rot"])
	rt.position.y -= surpresa.lift()
	if surpresa.upside():   # de cabeca para baixo no raio do disco
		var belly := Vector2(0, -85.0 * hs)
		rt.rotation = PI + sin(t * 3.0) * 0.25
		rt.position += belly - belly.rotated(rt.rotation)
	var lying := mounted and pose == "mduck"
	if lying:
		rt.position.y -= absf(sin(run_t * 0.9)) * 3.0   # rasteja
	challenge.hero_pos = rt.position
	world.shadow.position.x = HERO_X + (act["off"].x if not act.is_empty() else 0.0)
	Avatars.tick_costumes(hero, t)
	if invul > 0.0 and super_t <= 0.0:
		rt.visible = int(t * 16.0) % 2 == 0
	else:
		rt.visible = true
	if shield_node != null:
		shield_node.visible = shield
		if shield:
			shield_node.position = rt.position + Vector2(0, -35.0 if riding else -80.0)
			var sc2 := 1.0 + 0.05 * sin(t * 9.0)
			shield_node.scale = Vector2(sc2, sc2)
	# sombra
	var lift := clampf(-hero_y / 220.0, 0.0, 1.0)
	world.shadow.scale = Vector2((2.2 if lying else 1.0) - 0.45 * lift, 1.0 - 0.45 * lift)
	world.shadow.modulate.a = 1.0 - 0.5 * lift
	if aura_node != null and super_t > 0.0:
		aura_node.visible = true
		aura_node.position = rt.position + Vector2(0, -35.0 if riding else -82.0)
		var ap := 1.0 + 0.12 * sin(t * 12.0)
		aura_node.scale = Vector2(ap, ap)
		if super_t < 1.8:
			aura_node.visible = int(t * 10.0) % 2 == 0
	elif aura_node != null:
		aura_node.visible = false


# ----------------------------------------------------------- criar objetos

func _set_mult(m: int) -> void:
	if m == mult:
		return
	mult = m
	Events.combo_changed.emit(mult)


func _lose_apples() -> void:
	var have := int(Progress.run.get("apples", 0))
	if have <= 0 or run_mode == "practice":
		return
	var n := mini(have, clampi(ceili(float(have) * 0.2), 3, 15))
	Progress.lose_apples(n)
	if state != State.DESCENT:   # na descida, as macas voltam na propria ladeira
		director.scatter_apples(_hero_center(), n)
	Events.apples_lost.emit(n)
	hud.toast("-%d maçã%s: pegue de volta!" % [n, "" if n == 1 else "s"], 1.8)


func _hit() -> void:
	if surpresa.on():
		return
	streak = 0
	phase_hits += 1
	if autotest:
		var near := ""
		for o in director.obstacles:
			if absf(o.x - HERO_X) < 130.0:
				near += "%s " % o.kind
		print("AUTOTEST bateu fase=", phase + 1, " t=", snappedf(phase_t, 0.1), " em ", near, "chefao=", boss.active)
	_set_mult(1)
	_lose_apples()
	# quem protege some no lugar da vida: primeiro a montaria, depois o escudo, depois o companheiro
	if mounted:
		mounted = false
		invul = 1.4
		stumble_t = 0.4
		shake = 0.3
		Events.helper_lost.emit("mount")
		_burst(_hero_center(), Color(1.0, 0.92, 0.5), 16, 320.0)
		_banner("Orion foi embora! Pegue outro!", 1.8)
		return
	if shield:
		shield = false
		invul = 1.0
		shake = 0.2
		Events.shield_broken.emit()
		_burst(_hero_center(), Color(0.6, 0.9, 1.0), 16, 320.0)
		_banner("O escudo salvou!", 1.2)
		return
	if pet_on:
		pet_on = false
		pet.stop()
		invul = 1.4
		stumble_t = 0.4
		shake = 0.3
		Events.helper_lost.emit("pet")
		_burst(_hero_center(), Color(1.0, 0.8, 0.5), 14, 300.0)
		_banner("Totó fugiu! Pegue de novo!", 1.8)
		return
	if not (autotest and "--immortal" in OS.get_cmdline_user_args()):
		lives -= 1
	invul = cfg.invul
	stumble_t = 0.5
	shake = 0.35
	speed *= 0.6
	Events.hit_taken.emit(lives)
	_burst(_hero_center(), Color(1, 0.9, 0.4), 12, 280.0)
	if lives <= 0:
		_game_over()



func _collect(it) -> void:
	if state != State.PLAY:
		return
	var pos := Vector2(it.x, it.y)
	if it.kind == 0:
		streak += 1
		phase_apples += 1
		var nm := mini(1 + streak / 8, 4)
		if nm != mult:
			_set_mult(nm)
			_banner("Combo x%d!" % mult, 1.0)
		score += 10.0 * float(mult)
		Events.apple_collected.emit(mult)
		_burst(pos, Color(1, 0.4, 0.4), 5, 200.0)
	elif it.kind == 1:
		if lives < MAX_LIVES:
			lives += 1
		score += 25.0
		Events.heart_collected.emit()
		_burst(pos, Color(1, 0.4, 0.6), 12, 260.0)
		_banner("+1 vida!")
	elif it.kind == 3:
		shield = true
		score += 25.0
		Events.shield_collected.emit()
		_burst(pos, Color(0.6, 0.9, 1.0), 14, 280.0)
		_banner("Escudo!")
	elif it.kind == 4:
		pet_on = true
		pet.start(Costumes.pet_of(sel))
		score += 15.0
		Events.helper_gained.emit("pet")
		_burst(pos, Color(1.0, 0.8, 0.5), 14, 280.0)
		_banner("Totó chegou!", 1.6)
	elif it.kind == 5:
		mounted = true
		Progress.set_mounted(true)
		score += 30.0
		Events.helper_gained.emit("mount")
		_burst(pos, Color(1.0, 0.92, 0.5), 16, 300.0)
		_banner("Orion chegou!", 1.6)
	elif it.kind == 6:
		challenge.bucket_taken()
		score += 20.0
		Sound.play("shield")
		_burst(pos, Color(0.4, 0.75, 1.0), 14, 300.0)
	else:
		super_len = SUPER_TIME * maxf(0.6, 1.0 - 0.1 * float(dphase / 5))
		super_t = super_len
		score += 50.0
		Events.star_started.emit()
		_flash(Color(1.0, 0.95, 0.6))
		_burst(pos, Color(1, 0.9, 0.3), 18, 360.0)
		_banner("Superpoder!")


func _banner(txt: String, dur: float = 1.4) -> void:
	hud.show_banner(txt, dur)


func _flash(col: Color) -> void:
	fade.visible = true
	fade.color = Color(col.r, col.g, col.b, 0.55)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 0.5)
	tw.tween_callback(_fade_hide)


func _fade_hide() -> void:
	if fade.color.a <= 0.01:
		fade.visible = false


func _check_phase() -> void:
	if boss.active:
		return   # a fase so muda depois da luta
	var np := int(play_time / PHASE_TIME)
	if np == phase:
		return
	phase = np
	var b := phase % Biomes.count()
	var tw := create_tween()
	fade.visible = true
	tw.tween_property(fade, "color:a", 0.92, 0.3)
	tw.tween_callback(world.set_biome.bind(b))
	tw.tween_property(fade, "color:a", 0.0, 0.5)
	tw.tween_callback(_fade_hide)
	# A cada volta de 5 fases ha menos vidas de bonus (nunca zero: pelo menos 1 a cada 3 fases).
	var cyc := dphase / 5
	if lives < MAX_LIVES and (cyc == 0 or phase % mini(cyc + 1, 3) == 0):
		lives += 1
	hud.set_phase_text("Fase %d: %s" % [phase + 1, Biomes.name_of(b)])
	var lap := ""
	if phase >= Biomes.count():
		lap = "  (volta %d)" % (phase / Biomes.count() + 1)
	_banner("Fase %d: %s!%s" % [phase + 1, Biomes.name_of(b), lap], 2.6)
	Events.phase_changed.emit(phase, b)
	director.start_rain(5.0)
	hud.toast("Chuva de maçãs!", 3.0)


# ---------------------------------------------------------------- particulas

func _grab_particle() -> Part:
	var p: Part = parts[part_i]
	part_i = (part_i + 1) % parts.size()
	p.node.visible = true
	return p


func _burst(pos: Vector2, col: Color, count: int, spd: float) -> void:
	for i in count:
		var p := _grab_particle()
		p.node.position = pos
		p.node.modulate = col
		p.node.scale = Vector2.ONE * randf_range(0.5, 1.2)
		var a := randf() * TAU
		p.vel = Vector2(cos(a), sin(a)) * randf_range(0.3, 1.0) * spd
		p.life = randf_range(0.35, 0.75)
		p.max_life = p.life
		p.grav = 700.0


func _update_particles(delta: float) -> void:
	for p in parts:
		if p.life <= 0.0:
			continue
		p.life -= delta
		if p.life <= 0.0:
			p.node.visible = false
			continue
		p.vel.y += p.grav * delta
		p.node.position += p.vel * delta
		var k: float = p.life / p.max_life
		p.node.modulate.a = k
		p.node.scale = Vector2.ONE * (0.4 + 0.8 * k)
