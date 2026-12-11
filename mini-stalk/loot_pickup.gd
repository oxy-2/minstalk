extends Node2D

enum Item { MEDKIT, STIM, BANDAGE }

const PICKUP_RADIUS := 18.0
const SPRITE_SIZE := Vector2(32.0, 32.0)
const ITEM_TEXTURE_PATHS := {
	Item.MEDKIT: "res://assets/art/consumables/articifial intelignce 2 electric boogaloo/ai2.png",
	Item.STIM: "res://assets/art/consumables/morbing/Morphine.png",
	Item.BANDAGE: "res://assets/art/consumables/gauze/bandage.png",
}
const FALLBACK_COLORS := [Color(0.7, 0.18, 0.23), Color(0.15, 0.48, 0.7), Color(0.68, 0.48, 0.29)]

var item: int = Item.MEDKIT
var _sprite: Texture2D

func _ready() -> void:
	item = randi_range(Item.MEDKIT, Item.BANDAGE)
	z_index = 1
	# A missing or unimported sprite must not prevent the pickup script from loading.
	var texture_path: String = ITEM_TEXTURE_PATHS[item]
	if ResourceLoader.exists(texture_path):
		_sprite = ResourceLoader.load(texture_path) as Texture2D
	if _sprite == null:
		push_warning("Loot sprite unavailable: " + texture_path)
	queue_redraw()

func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or player.is_queued_for_deletion():
		return
	if global_position.distance_squared_to(player.global_position) > PICKUP_RADIUS * PICKUP_RADIUS:
		return

	var inventory := get_tree().get_first_node_in_group("loot_inventory")
	if inventory != null and inventory.call("add_loot", item):
		queue_free()

func _draw() -> void:
	if _sprite != null:
		draw_texture_rect(_sprite, Rect2(-SPRITE_SIZE * 0.5, SPRITE_SIZE), false)
		return
	draw_circle(Vector2.ZERO, 9.0, Color(0.1, 0.1, 0.1))
	draw_circle(Vector2.ZERO, 7.0, FALLBACK_COLORS[item])
