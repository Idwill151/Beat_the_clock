extends Area2D

var openable = false
#var player_body: Node2D = null
#@export var sprite = $Sprite2D
@export var destination: String
signal change_level


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if openable and Input.is_key_pressed(KEY_UP):
		#emit_signal("change_level",destination,player_body.x,player_body.y)
		emit_signal("change_level",destination)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		openable = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		openable = false
