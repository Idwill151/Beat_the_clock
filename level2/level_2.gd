extends Node2D
@onready var break_tree: Sprite2D = $Scenery/breakable_tree/break_tree
@onready var breakable_tree_shape: CollisionShape2D = $Scenery/breakable_tree/breakable_tree_shape
signal level_change
signal timer_restart
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _setup_level():
	var main = get_parent()
	main.timer_restart.connect(reset)
	var doors = $".".get_node_or_null("Doors")
	if doors:
		for door in doors.get_children():
			door.change_level.connect(_change_level)

func _on_breakable_area_area_entered(area: Area2D) -> void:
	if area.name == "axe_box":
		breakable_tree_shape.set_deferred("disabled", true)
		break_tree.modulate = Color("5D6658")

func _change_level(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest, old_pos)

func reset():
	timer_restart.emit()
