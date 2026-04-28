extends Node2D
signal level_change
signal timer_restart
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _setup_level():
	#$Doors/Door2.monitoring = false
	var main = get_parent()
	main.timer_restart.connect(reset)
	var doors = $".".get_node_or_null("Doors")
	if doors:
		for door in doors.get_children():
			door.change_level.connect(_change_level)
			
func _change_level(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest, old_pos)
	
func reset():
	timer_restart.emit()
	
	
