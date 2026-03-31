extends CharacterBody2D
@onready var body_animation: AnimatedSprite2D = $body_animation
@onready var left_arm_animation: AnimatedSprite2D = $left_arm_animation
@onready var right_arm_animation: AnimatedSprite2D = $right_arm_animation
@onready var sword: Sprite2D = $sword

@export var max_health: int = 100
@export var right_hand_item: Item
var current_health: int = max_health

var time : float = 0
var can_move = true
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var is_attacking = false
var direction = 14
var cur_right_animattion = "blank"
var has_sheild = false

func _physics_process(delta: float) -> void:
	if not can_move:
		return
	# Add the gravity.
	if velocity.x > 1 or velocity.x < -1:
		body_animation.animation = "run"
		left_arm_animation.animation = "sword_run"
		right_arm_animation.animation = cur_right_animattion
	else:
		body_animation.animation = "idle"
		left_arm_animation.animation = "sword_run" 
		right_arm_animation.animation = "blank"
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Input.is_action_just_pressed("attack") and !is_attacking:
		attack()
	if Input.is_action_just_pressed("parry"):
		parry()
		
	if direction == 1.0:
		body_animation.flip_h = false
		left_arm_animation.flip_h = false
		right_arm_animation.flip_h = false
		update_weapon_position()
	elif direction == -1:
		body_animation.flip_h = true
		left_arm_animation.flip_h = true
		right_arm_animation.flip_h = true
		update_weapon_position()

	move_and_slide()

func update_weapon_position():
	sword.position.x = 12 * direction   # move left/right
	sword.scale.x = direction           # flip sprite
	
func attack():
	if is_attacking:
		return
	left_arm_animation.visible = false
	is_attacking = true
	sword.visible = true
	
	var start_angle
	var end_angle

	if direction == 1:
		start_angle = deg_to_rad(-90)
		end_angle   = deg_to_rad(90)
	else:
		start_angle = deg_to_rad(90)
		end_angle   = deg_to_rad(-90)

	sword.rotation = start_angle

	var tween = create_tween()
	tween.tween_property(sword, "rotation", end_angle, 0.5)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)

	await tween.finished

	sword.visible = false
	sword.rotation = 0
	is_attacking = false
	left_arm_animation.visible = true
	
func parry():
	right_arm_animation.play("parry")
	await right_arm_animation.animation_finished
	right_arm_animation.animation = "blank"

func obtain_sheild():
	has_sheild = true
	cur_right_animattion = "sheild"

func take_damage(amount:int) -> void:
	current_health -= amount
	current_health = clamp(current_health, 0, max_health)
	print("Player health: ", current_health)
	if current_health <= 0:
		die()
func die() -> void:
	queue_free()


	
 
		
