extends Node2D
signal win


var hourglass_hits_left = 3
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_hourglass_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attacks"):
		print_debug("hit")
		if hourglass_hits_left > 0:
			$breaking.play()
			hourglass_hits_left -= 1
		else:
			$broke.play()
			$hourglass/animation.stop()
			win.emit()
