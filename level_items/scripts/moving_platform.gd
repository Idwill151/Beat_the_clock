extends Node2D
@onready var animatable_body_2d: AnimatableBody2D = $AnimatableBody2D
@onready var button: Node2D = $AnimatableBody2D/button

@export var offset = Vector2(550,0) #change
@export var duration = 1


var on_platform = false
var moving = false
var target_position := Vector2.ZERO
var start_position: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_position = position
	button.pressed.connect(decide_if_move)

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	pass

func start_tween():
	var tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops(1).set_parallel(false)
	tween.tween_property($AnimatableBody2D, "position", offset,duration /2.0)
	tween.tween_property($AnimatableBody2D, "position", Vector2.ZERO,duration/2.0)
	await tween.finished
	moving = false
	button.change_sprite(false)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		on_platform = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		on_platform = false

func decide_if_move(_col: String):
	if on_platform == true and not moving:
		moving = true
		await start_tween()
	else: 
		button.change_sprite(false)
