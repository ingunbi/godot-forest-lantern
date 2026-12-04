extends Area2D
@export var action_id: String = ""
@export var caption: String = "살펴보기"
@export var item_id: String = ""
func _ready() -> void:
    var game = get_tree().get_first_node_in_group("world")
    if action_id == "crystal" and game.collected.has(item_id): queue_free()
