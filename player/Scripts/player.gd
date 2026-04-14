extends CharacterBody2D

@export var inv: Inv


@onready var body_animation: AnimatedSprite2D = $body_animation
@onready var left_arm_animation: AnimatedSprite2D = $left_arm_animation
@onready var right_arm_animation: AnimatedSprite2D = $right_arm_animation
@onready var sword: Sprite2D = $sword
#Health bar
@onready var health_bar = $Healthbar
@onready var parry_shape = $PlayerParrybox/ParryShape
@onready var sword_hitbox = $sword/SwordHitbox/SwordShape

@export var health: int = 100
@export var max_health: int = 100
@export var min_health: int = 0
@export var right_hand_item: Item
var current_health: int = max_health

#parry variables
@export var parry_window: float = 0.2 
var is_parrying: bool = false
var is_blocking: bool = false



var time : float = 0
var can_move = true
const SPEED = 300.0
const JUMP_VELOCITY = -450.0
var is_attacking = false
var direction = 14
var cur_right_animattion = "blank"
var has_sheild = false

func _ready():

	health_bar.max_value = max_health

	health_bar.value = current_health
	#Turn off the parry hitbox
	parry_shape.disabled = true
	
func _physics_process(delta: float) -> void:
	if not can_move:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	#Only when having the shield the parry will work
	if Input.is_action_just_pressed("parry") and !is_parrying and has_sheild:
		parry()
	#hold the button to block
	if Input.is_action_just_pressed("parry") and has_sheild:
		is_blocking =  true
	else:
		is_blocking = false
			
	# Add the gravity.
	#if velocity.x > 1 or velocity.x < -1:
		#body_animation.animation = "run"
		#left_arm_animation.animation = "sword_run"
		#right_arm_animation.animation = cur_right_animattion
	#else:
		#body_animation.animation = "idle"
		#left_arm_animation.animation = "sword_run" 
		#right_arm_animation.animation = "blank"
	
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
	
	if Input.is_action_just_pressed("attack") and !is_attacking and !is_parrying and !is_blocking:
		attack()
	#Input logic for parrying
	# Tap the button to trigger the parry window
	#if Input.is_action_just_pressed("parry") and !is_parrying:
		#parry()
		
	# Hold the button to block 
	#if Input.is_action_pressed("parry"):
		#is_blocking = true
	#else:
		#is_blocking = false
	# Only when having the shield the parry will work
	if Input.is_action_just_pressed("parry") and !is_parrying and has_sheild:
		parry()
		
	# Hold the button to block 
	if Input.is_action_pressed("parry") and has_sheild:
		is_blocking = true
	else:
		is_blocking = false
	if velocity.x != 0:
		body_animation.animation = "run"
		left_arm_animation.animation = "sword_run"
	else:
		body_animation.animation = "idle"
		left_arm_animation.animation = "sword_run"
		
	# Right Arm (Shield / Parry)
	if is_parrying:
		pass 
	elif is_blocking:
		right_arm_animation.animation = cur_right_animattion 
	else:
		# Not blocking or parrying: Show shield if running, hide if idle
		if velocity.x != 0:
			right_arm_animation.animation = cur_right_animattion 
		else:
			right_arm_animation.animation = "blank"
			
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
	
	is_attacking = true
	sword.visible = true
	left_arm_animation.visible = false
	
	
	sword_hitbox.disabled = false
	
	var start_angle = deg_to_rad(-90) if direction == 1 else deg_to_rad(90)
	var end_angle = deg_to_rad(90) if direction == 1 else deg_to_rad(-90)
	sword.rotation = start_angle

	var tween = create_tween()
	tween.tween_property(sword, "rotation", end_angle, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	await tween.finished

	
	sword_hitbox.disabled = true
	
	sword.visible = false
	is_attacking = false
	left_arm_animation.visible = true
	
	
func parry():
	is_parrying = true
	right_arm_animation.play("parry")
	#Creating a temporary timer for the parry window
	get_tree().create_timer(parry_window).timeout.connect(_on_parry_window_closed)
	await right_arm_animation.animation_finished
	right_arm_animation.animation = "blank"
	
func _on_parry_window_closed():
	is_parrying = false
func obtain_sheild():
	has_sheild = true
	cur_right_animattion = "sheild"
	parry_shape.disabled = true

func take_damage(amount:int) -> void:
	if is_parrying:
		print("Perfect parry! 0 damage taken.")
		return
	elif is_blocking:
		print("Blocked! Damage taken")
		amount = int(amount * 0.5)
	else:
		print("Direct hit!")
	
	current_health -= amount
	current_health = clamp(current_health, 0, max_health)
	health_bar.value = current_health
	print("Player health: ", current_health)
	if current_health <= 0:
		die()
func die() -> void:
	queue_free()

func _on_player_parrybox_area_entered(area: Area2D) -> void:
	# Check if the thing hitting our parry box is tagged as an enemy attack
	if area.is_in_group("enemy_attacks"):
		print("SUCCESSFUL PARRY!")
		
		# Find the Enemy root node 
		var enemy = area.get_parent()
		
		if enemy and enemy.has_method("stagger"):
			enemy.stagger(has_sheild)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	
	# Check if the thing touching our body is an enemy attack
	if area.is_in_group("enemy_attacks"):
		#check if the player is blocking
		if is_blocking:
			print("Attack blocked! Stagger enemy")
		var enemy = area.get_parent()
		
		if enemy and enemy.has_method("stagger"):
			enemy.stagger(has_sheild)
			take_damage(5)
		else:
			print("Direct hit taken 10 damage")
			take_damage(10)
			
func collect(item):
	inv.insert(item)
