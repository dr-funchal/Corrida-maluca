extends "res://screens/list_menu.gd"
## Guarda-roupa: compra e escolhe fantasias, companheiro e montaria com as macas do jogador.

const Avatars = preload("res://game/avatars.gd")
const Players = preload("res://data/players.gd")
const Costumes = preload("res://data/costumes.gd")
const ArtW = preload("res://art.gd")
const ShapeW = preload("res://shape.gd")

var player := 0
var _hero: Dictionary = {}
var _pet: Node2D


func setup() -> void:
	px = 24.0
	pw = 760.0
	font = 27
	super.setup()


func open_for(p: int) -> void:
	player = p
	if not _hero.is_empty():
		_hero["root"].queue_free()
	_hero = Avatars.build_hero(p, self, true)
	_hero["root"].scale = Vector2.ONE * Players.hero_scale(p) * 1.1
	_hero["root"].position = Vector2(1010, 470)
	if _pet == null:
		_pet = ShapeW.new()
		_pet.painter = func(c: CanvasItem) -> void: ArtW.pet_dog(c)
		_pet.scale = Vector2(1.1, 1.1)
		_pet.position = Vector2(1120, 540)
		add_child(_pet)
	_rebuild()
	super.open("Guarda-roupa de %s" % Players.name_of(p), "", _items(), 0)
	_sub.text = "Maçãs: %d" % Save.apples(p)
	_sync_preview()


func _items() -> Array:
	var out: Array = []
	for it in Costumes.LIST:
		var id: String = it["id"]
		var tag := ""
		if Save.equipped(player, it["slot"]) == id and Save.owns(player, id):
			tag = "[usando]"
		elif Save.owns(player, id):
			tag = "[tenho]"
		else:
			tag = "%d maçãs" % int(it["price"])
		out.append({"id": id, "text": "%s: %s   %s" % [Costumes.SLOT_NAMES[it["slot"]], it["name"], tag]})
	return out


func _rebuild() -> void:
	pass


func _on_ok(item: Dictionary) -> void:
	var id: String = item["id"]
	var it: Dictionary = Costumes.item(id)
	var slot: String = it["slot"]
	if not Save.owns(player, id):
		if not Save.spend_apples(player, int(it["price"])):
			show_message("Faltam %d maçãs" % (int(it["price"]) - Save.apples(player)))
			Sound.play("hit")
			return
		Save.player(player)["costumes"].append(id)
		Save.set_equipped(player, slot, id)
		Events.purchase_made.emit(player)
		Sound.play("heart")
		show_message("Comprou: %s!" % it["name"])
	elif Save.equipped(player, slot) == id:
		Save.set_equipped(player, slot, "")
		Sound.play("blip")
	else:
		Save.set_equipped(player, slot, id)
		Sound.play("shield")
	items = _items()
	refresh()
	_sub.text = "Maçãs: %d  ·  ajudantes aparecem na corrida" % Save.apples(player)
	_sync_preview()


func _sync_preview() -> void:
	Avatars.apply_costumes(_hero, player)
	var mounted: bool = Save.equipped(player, "mount") == "orion" and Save.owns(player, "orion") and Avatars.has_mount(player)
	Avatars.set_pose(_hero, "mstand" if mounted else "stand", player)
	_pet.visible = Save.equipped(player, "pet") == "toto" and Save.owns(player, "toto")
