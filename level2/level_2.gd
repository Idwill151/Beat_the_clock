extends Node2D
@onready var break_tree: Sprite2D = $Scenery/breakable_tree/break_tree
@onready var breakable_tree_shape: CollisionShape2D = $Scenery/breakable_tree/breakable_tree_shape


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass





func _on_breakable_area_area_entered(area: Area2D) -> void:
	breakable_tree_shape.set_deferred("disabled", true)
	break_tree.modulate = Color("5D6658")
