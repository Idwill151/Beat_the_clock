extends Node2D
signal level_change

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()
	Global.in_combat_zone = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _setup_level():
	var doors = $".".get_node_or_null("Doors")
	if doors:
		for door in doors.get_children():
			door.change_level.connect(_change_level)
			
func _change_level(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest, old_pos)
	
