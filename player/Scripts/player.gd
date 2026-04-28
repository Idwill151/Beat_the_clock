extends CharacterBody2D

@export var inv: Inv
signal player_died

@onready var body_animation: AnimatedSprite2D = $body_animation
@onready var left_arm_animation: AnimatedSprite2D = $left_arm_animation
@onready var right_arm_animation: AnimatedSprite2D = $right_arm_animation
#weapon stuff
@onready var sword: Sprite2D = $sword
@onready var axe: Sprite2D = $axe
@onready var parry_shape = $PlayerParrybox/ParryShape
@onready var sword_shape = $sword/SwordHitbox/SwordShape
@onready var axe_box: Area2D = $axe/axe_box
@onready var sword_hitbox: Area2D = $sword/SwordHitbox

@onready var axe_shape: CollisionShape2D = $axe/axe_box/axe_shape

@onready var cur_weapon = sword
@onready var cur_box = axe_box
@onready var cur_weapon_shape = sword_shape

@onready var cur_left_arm_animation = "sword_run"
#Health bar
@onready var health_bar = $Healthbar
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
var direction = 1
var cur_right_animattion = "blank"
var has_sheild = false
var has_axe_handle = false
var has_axe_head = false

func _ready():
	cur_box.set_deferred("monitorable",false)
	var main = get_parent()
	main.timer_restart.connect(reset)
	health_bar.max_value = max_health

	health_bar.value = current_health
	#Turn off the parry hitbox
	parry_shape.set_deferred('disabled',true)

	
	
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
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.

	var temp_dir  = Input.get_axis("left", "right")
	if temp_dir:
		direction = temp_dir
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Input.is_action_just_pressed("attack") and !is_attacking and !is_parrying and !is_blocking:
		attack()
	#Input logic for parrying
	# Tap the button to trigger the parry window
	if has_sheild and Input.is_action_just_pressed("parry") and !is_parrying:
		parry()
		
	# Hold the button to block 
	if Input.is_action_pressed("parry") and has_sheild:
		is_blocking = true
	else:
		is_blocking = false
	if velocity.x != 0:
		body_animation.animation = "run"
		left_arm_animation.animation = cur_left_arm_animation
	else:
		body_animation.animation = "idle"
		left_arm_animation.animation = cur_left_arm_animation
		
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
			
	if direction == 1:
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
	cur_weapon.position.x = 12 * direction   # move left/right
	cur_weapon.scale.x = direction           # flip sprite
	
func attack():
	if is_attacking:
		return
	
	is_attacking = true
	#cur_box.monitorable = true
	#cur_weapon_shape.disabled = false
	cur_box.set_deferred("monitorable",true)
	cur_weapon_shape.set_deferred('disabled',false)
	cur_weapon.visible = true
	left_arm_animation.visible = false
	
	
	var start_angle = deg_to_rad(-90) if direction == 1 else deg_to_rad(90)
	var end_angle = deg_to_rad(90) if direction == 1 else deg_to_rad(-90)
	cur_weapon.rotation = start_angle

	var tween = create_tween()
	tween.tween_property(cur_weapon, "rotation", end_angle, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	await tween.finished

	
	#cur_weapon_shape.disabled = true
	#cur_box.monitorable = falses
	cur_box.set_deferred("monitorable",false)
	cur_weapon_shape.set_deferred('disabled',true)
	cur_weapon.visible = false
	is_attacking = false
	left_arm_animation.visible = true
	
	
func parry():
	parry_shape.set_deferred('disabled', false)
	is_parrying = true
	right_arm_animation.play("parry")
	#Creating a temporary timer for the parry window
	get_tree().create_timer(parry_window).timeout.connect(_on_parry_window_closed)
	await right_arm_animation.animation_finished
	right_arm_animation.animation = "blank"
	parry_shape.set_deferred("disabled", true)
	
func _on_parry_window_closed():
	is_parrying = false
	
	
func obtain_sheild():
	has_sheild = true
	cur_right_animattion = "sheild"
	
	#parry_shape.disabled = true

func _remove_sheild():
	has_sheild = false
	cur_right_animattion = "blank"
	
	
func take_damage(amount:int) -> void:
	if is_parrying:
		#print_debug("Perfect parry! 0 damage taken.")
		return
	elif is_blocking:
		#print_debug("Blocked! Damage taken")
		amount = int(amount * 0.5)
	else:
		#print_debug("Direct hit!")
		pass
	
	current_health -= amount
	current_health = clamp(current_health, 0, max_health)
	health_bar.value = current_health
	#print("Player health: ", current_health)
	if current_health <= 0:
		die()

func reset():
	_remove_sheild()
	change_weapon("sword")
	has_axe_handle = false
	has_axe_head = false
	current_health = max_health
	health_bar.value = current_health
	

func die() -> void:
	reset()
	player_died.emit()

func play_anim():
	var anim = $time_animation
	anim.visible = true
	anim.play()
	$sound.play()
	await anim.animation_finished
	anim.visible = false
	
func _on_player_parrybox_area_entered(area: Area2D) -> void:
	# Check if the thing hitting our parry box is tagged as an enemy attack
	if area.is_in_group("enemy_attacks"):
		#print("SUCCESSFUL PARRY!")
		
		# Find the Enemy root node 
		var enemy = area.get_parent()
		
		if enemy and enemy.has_method("stagger"):
			enemy.stagger(has_sheild)


func _on_hurtbox_area_entered(area: Area2D) -> void:
	#print(area.name)
	# Check if the thing touching our body is an enemy attack
	if area.is_in_group("enemy_attacks"):
		#check if the player is blocking
		if is_blocking:
			pass
			#print("Attack blocked! Stagger enemy")
		var enemy = area.get_parent()
		
		if enemy and enemy.has_method("stagger"):
			enemy.stagger(has_sheild)
			take_damage(5)
		else:
			#print("Direct hit taken 10 damage")
			take_damage(10)
			
func collect(item):
	inv.insert(item)
	if item.name == "handle":
		has_axe_handle = true
	if item.name == "axe_head":
		has_axe_head = true
	if has_axe_handle and has_axe_head:
		change_weapon('axe')

func change_weapon(weapon:String):
	if weapon == "axe" or weapon == "ax":
		cur_weapon = axe
		cur_weapon_shape = axe_shape
		cur_box = axe_box
		cur_left_arm_animation = "axe_run"
		
	else: 
		cur_weapon = sword
		cur_weapon_shape = sword_shape
		cur_box = sword_hitbox
		cur_left_arm_animation = "sword_run"
