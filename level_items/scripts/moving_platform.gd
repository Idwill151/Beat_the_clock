extends Node2D
@onready var animatable_body_2d: AnimatableBody2D = $AnimatableBody2D
@onready var button: Node2D = $AnimatableBody2D/button

@export var offset = Vector2(550,0) #change
@export var duration = 1

var on_platform = false
var moving = false
var target_position := Vector2.ZERO
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.pressed.connect(decide_if_move)

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if target_position.y < $AnimatableBody2D.position.y:
		# moving UP → ignore player
		$AnimatableBody2D.set_collision_mask_value(1, false)
	else:
		# moving DOWN → collide with player
		$AnimatableBody2D.set_collision_mask_value(1, true)

func start_tween():
	var tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops(1).set_parallel(false)
	tween.tween_property(self, "target_position", offset, duration/2)
	tween.tween_property(self, "target_position", Vector2.ZERO, duration/2)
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
