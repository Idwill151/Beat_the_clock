extends Node2D

var color: Color:
	set(value):
		color = value
		if is_inside_tree():
			$Sprite2D.self_modulate = color
				
# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func change_transparancy(on: bool):
	if on:
		$Sprite2D.self_modulate.a = 1
		$CollisionShape2D.disabled = false
	else: 
		$Sprite2D.self_modulate.a = 0.2
		$CollisionShape2D.disabled = true
