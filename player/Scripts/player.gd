extends CharacterBody2D

@export var inv: Inv
signal player_died

@onready var body_animation: AnimatedSprite2D = $body_animation
@onready var left_arm_animation: AnimatedSprite2D = $left_arm_animation
@onready var right_arm_animation: AnimatedSprite2D = $right_arm_animation
#weapon stuff
@onready var sword: Sprite2D = $sword
@onready var axe: Sprite2D = $axe
@onready var parry_shape_norm = $PlayerParrybox/ParryShape
@onready var parry_shape_flip: CollisionShape2D = $PlayerParrybox/ParryShapeFlip
@onready var parry_shape = parry_shape_norm
@onready var sword_shape = $sword/SwordHitbox/SwordShape
@onready var axe_box: Area2D = $axe/axe_box
@onready var sword_hitbox: Area2D = $sword/SwordHitbox

@onready var axe_shape: CollisionShape2D = $axe/axe_box/axe_shape

@onready var cur_weapon = sword
@onready var cur_box = sword_hitbox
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
	attack()
	
	
func _physics_process(delta: float) -> void:
	if not can_move:
		return
	if not is_on_floor():
		velocity += 2*get_gravity() * delta
	#Only when having the shield the parry will work
	if Input.is_action_just_pressed("parry") and !is_parrying and has_sheild:
		parry()

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		$soundEffects/jump.play()
	# Get the input direction and handle the movement/deceleration.

	var temp_dir  = Input.get_axis("left", "right")
	if temp_dir:
		direction = temp_dir
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if Input.is_action_just_pressed("attack") and !is_attacking and !is_parrying:
		$soundEffects/attack.play()
		attack()
		
		

	if velocity.x != 0:
		body_animation.animation = "run"
		left_arm_animation.animation = cur_left_arm_animation
	else:
		body_animation.animation = "idle"
		left_arm_animation.animation = cur_left_arm_animation
		
	# Right Arm (Shield / Parry)
	if is_parrying:
		pass 
	#elif is_blocking:
		#right_arm_animation.animation = cur_right_animattion 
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
		
		parry_shape = parry_shape_norm
		
		update_weapon_position()
	elif direction == -1:
		body_animation.flip_h = true
		left_arm_animation.flip_h = true
		right_arm_animation.flip_h = true
		parry_shape = parry_shape_flip
		update_weapon_position()

	move_and_slide()

func update_weapon_position():
	cur_weapon.position.x = 12 * direction   # move left/right
	cur_weapon.scale.x = direction           # flip sprite
	
func attack():
	if is_attacking:
		return
	
	is_attacking = true
	cur_box.monitorable = true
	cur_weapon_shape.disabled = false
	#cur_box.set_deferred("monitorable",true)
	#cur_weapon_shape.set_deferred('disabled',false)
	cur_weapon.visible = true
	left_arm_animation.visible = false
	
	
	var start_angle = deg_to_rad(-90) if direction == 1 else deg_to_rad(90)
	var end_angle = deg_to_rad(90) if direction == 1 else deg_to_rad(-90)
	cur_weapon.rotation = start_angle

	var tween = create_tween()
	tween.tween_property(cur_weapon, "rotation", end_angle, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	await tween.finished
	cur_weapon_shape.disabled = true
	cur_box.monitorable = false
	#cur_box.set_deferred("monitorable",false)
	#cur_weapon_shape.set_deferred('disabled',true)
	cur_weapon.visible = false
	is_attacking = false
	left_arm_animation.visible = true
	
	
func parry():
	parry_shape.set_deferred('disabled', false)
	is_parrying = true
	right_arm_animation.animation = "parry"
	right_arm_animation.play()
	#Creating a temporary timer for the parry window
	#get_tree().create_timer(parry_window).timeout.connect(_on_parry_window_closed)
	await right_arm_animation.animation_finished
	right_arm_animation.animation = "blank"
	right_arm_animation.play()
	parry_shape_norm.set_deferred("disabled", true)
	parry_shape_flip.set_deferred("disabled", true)
	is_parrying = false
	
func _on_parry_window_closed():
	is_parrying = false
	
	
func obtain_sheild():
	has_sheild = true
	cur_right_animattion = "sheild"
	

func _remove_sheild():
	has_sheild = false
	cur_right_animattion = "blank"
	
	
func take_damage(amount:int) -> void:
	if is_parrying:
		return
	
	current_health -= amount
	current_health = clamp(current_health, 0, max_health)
	health_bar.value = current_health
	if current_health <= 0:
		die()

func reset():
	_remove_sheild()
	change_weapon("sword")
	has_axe_handle = false
	has_axe_head = false
	current_health = max_health
	health_bar.value = current_health
	inv.clear()
	

func die() -> void:
	reset()
	player_died.emit()

func play_anim():
	var anim = $time_animation
	anim.visible = true
	anim.play()
	$soundEffects/restart.play()
	await anim.animation_finished
	anim.visible = false
	
func _on_player_parrybox_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy_attacks"):
		# Find the Enemy root node 
		var enemy = area.get_parent()
		
		if enemy and enemy.has_method("stagger"):
			enemy.stagger(direction)
			$soundEffects/parry.play()


			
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
