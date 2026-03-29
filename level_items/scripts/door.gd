extends Area2D

var openable = false

#@export var sprite = $Sprite2D
@export var destination: Node2D 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#sprite.texture = resource.texture
	#sprite.destination = resource.destination
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if openable and Input.is_key_pressed(KEY_UP):
		print("You can go into the next room")
		print("that room is ")
	



func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		openable = true


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		openable = false
