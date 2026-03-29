extends Node2D
@onready var animatable_body_2d: AnimatableBody2D = $AnimatableBody2D

@export var offset = Vector2(550,0) #change
@export var duration = 1

var on_platform = false
var moving = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#start_tween()
	pass

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if on_platform == true and Input.is_key_pressed(KEY_UP) and not moving:
		moving = true
		start_tween()

func start_tween():
	print("starting TWEEN")
	var tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops(1).set_parallel(false)
	tween.tween_property($AnimatableBody2D, "position", offset,duration /2)
	tween.tween_property($AnimatableBody2D, "position", Vector2.ZERO,duration/2)
	moving = false


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		on_platform = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		on_platform = false
