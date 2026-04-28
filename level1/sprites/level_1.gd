extends Node2D
signal level_change
signal timer_restart
var player
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()
	$Doors/Door2.monitoring = false
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _setup_level():
	#$Doors/Door2.monitoring = false
	var main = get_parent()
	main.timer_restart.connect(reset)
	player = main.get_node("Player")
	var doors = $".".get_node_or_null("Doors")
	if doors:
		for door in doors.get_children():
			door.change_level.connect(_change_level)
			
func _change_level(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest, old_pos)
	
func reset():
	timer_restart.emit()
	
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		if player.inv.has("key"):
			$Doors/Door2.monitoring = true
