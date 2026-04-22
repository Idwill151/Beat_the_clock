extends StaticBody2D

@export var item: InvItem
var player = null


# Called when the node enters the scene tree for the first time.
		
func player_collect():
	player.collect(item)
	


func _on_key_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		player_collect()
		await get_tree().create_timer(0.1).timeout
		self.queue_free()
