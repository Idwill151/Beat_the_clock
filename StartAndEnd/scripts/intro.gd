extends Node2D
signal level_change
signal timer_restart

# Called when the node enters the scene tree for the first time.


func _ready() -> void:
	var main = get_parent()
	main.timer_restart.connect(reset)
	var wizzard = get_node("Wizzard")
	wizzard.wizzard_done.connect(begin_game)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func begin_game():
	emit_signal("level_change","res://level1/scenes/level_1.tscn",Vector2(0,0))
	
func reset():
	timer_restart.emit()
