extends "res://screens/card_grid.gd"
## Guarda-roupa: compra e escolhe fantasias, companheiro e montaria com as macas do jogador.
## Quem esta escolhendo ja se ve com a fantasia no espelho, antes de comprar.

const Costumes = preload("res://data/costumes.gd")
const ArtW = preload("res://art.gd")
const ShapeW = preload("res://shape.gd")
const MIRROR := Vector2(1030, 530)
const COLORS := {"head": Color(0.93, 0.42, 0.66), "face": Color(0.30, 0.62, 0.95), "back": Color(0.95, 0.62, 0.25), "pet": Color(0.35, 0.72, 0.42), "mount": Color(0.56, 0.42, 0.90)}

var player := 0
var _hero: Dictionary = {}
var _pet: Sprite2D
var _bag: Label


func setup() -> void:
	cols = 4
	card = Vector2(176, 232)
	origin = Vector2(48, 122)
	gap = 14.0
	rows_shown = 2
	super.setup()
	add_child(UiKit.panel(Vector2(822, 122), Vector2(416, 478), Color(0.55, 0.78, 1.0, 0.35), Color(1, 1, 1, 0.8), 6, 60))
	var floor_ := ShapeW.new()
	floor_.painter = func(c: CanvasItem) -> void: ArtW.ell(c, Vector2.ZERO, 180.0, 30.0, Color(0.95, 0.85, 1.0, 0.5))
	floor_.position = MIRROR
	add_child(floor_)
	add_child(UiKit.panel(Vector2(1052, 30), Vector2(180, 64), Color(0.90, 0.25, 0.32), Color.WHITE, 4, 32))
	add_child(UiKit.icon("apple", Vector2(1088, 60), 66))
	_bag = UiKit.label("", 38, Color.WHITE, Vector2(1118, 34), Vector2(108, 54))
	add_child(_bag)


func open_for(p: int) -> void:
	player = p
	if not _hero.is_empty():
		_hero["root"].queue_free()
	_hero = Avatars.build_hero(p, self, true)
	_hero["root"].scale = Vector2.ONE * Players.hero_scale(p) * 1.75
	_hero["root"].position = MIRROR
	if _pet == null:
		_pet = UiKit.icon("pet_toto", MIRROR + Vector2(118, -28), 170)
		add_child(_pet)
	super.open("Guarda-roupa", _items(), 0, p)


func _items() -> Array:
	_bag.text = str(Save.apples(player))
	var out: Array = []
	for it in Costumes.LIST:
		var id: String = it["id"]
		var d := {"id": id, "icon": id, "text": "Usar", "col": COLORS[it["slot"]], "say": "loja_" + id, "desc": it["name"]}
		if not Save.owns(player, id):
			d["price"] = int(it["price"])
			d["enough"] = Save.apples(player) >= int(it["price"])
			d["desc"] = "%s: %d maçãs" % [it["name"], int(it["price"])]
		elif Save.equipped(player, it["slot"]) == id:
			d["check"] = true
			d["text"] = "Tirar"
		out.append(d)
	return out


func _select() -> void:
	super._select()
	_sync_preview()


func _on_ok(item: Dictionary) -> void:
	var id: String = item["id"]
	var it: Dictionary = Costumes.item(id)
	var slot: String = it["slot"]
	var bought := false
	if not Save.owns(player, id):
		if not Save.spend_apples(player, int(it["price"])):
			show_message("Faltam %d maçãs. Corra para juntar mais!" % (int(it["price"]) - Save.apples(player)), "loja_faltam")
			Sound.play("hit")
			return
		Save.player(player)["costumes"].append(id)
		Save.set_equipped(player, slot, id)
		Events.purchase_made.emit(player)
		Sound.play("heart")
		bought = true
	elif Save.equipped(player, slot) == id:
		Save.set_equipped(player, slot, "")
		Sound.play("blip")
	else:
		Save.set_equipped(player, slot, id)
		Sound.play("shield")
	items = _items()
	refresh()
	_select()
	_say_t = -1.0
	if bought:
		show_message("É seu: %s!" % it["name"], "loja_comprou")
		_shake = 0.0
	# mostra como ficou de verdade (com ou sem a peca)
	_wear("")


func _sync_preview() -> void:
	_wear(str(items[sel]["id"]) if not items.is_empty() else "")


## Veste o boneco do espelho com o que esta em uso mais a peca 'try_on'.
func _wear(try_on: String) -> void:
	Avatars.apply_costumes(_hero, player, try_on)
	var mounted: bool = (try_on == "orion" or Save.equipped(player, "mount") == "orion" and Save.owns(player, "orion")) and Avatars.has_mount(player)
	Avatars.set_pose(_hero, "mstand" if mounted else "stand", player)
	var pet: String = try_on if Costumes.PETS.has(try_on) else Costumes.pet_of(player)
	_pet.visible = pet != ""
	if pet != "":
		_pet.texture = load("res://icones/%s.png" % Costumes.PETS[pet])
