extends CharacterBody2D

@export var player: CharacterBody2D
@export var SPEED: int = 50
@export var CHASE_SPEED: int = 150
@export var ACCELERATION: int = 300

# Attack Variables
@export var attack_range: float = 40.0
@export var attack_cooldown: float = 1.0
var can_attack: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast: RayCast2D = $AnimatedSprite2D/RayCast2D
@onready var timer = $Timer 
@onready var hurtbox = $Hurtbox
@onready var parrybox = $Parrybox

#buffer
var l_cancel = 0
var cooldown = 0
var shield_buffer = 0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction: Vector2 = Vector2(1, 0) 
var right_bounds: Vector2
var left_bounds: Vector2

# Added ATTACK state
enum States {
	WANDER,
	CHASE,
	ATTACK
}
var current_state = States.WANDER

func _ready() -> void:
	# The enemy will pace around until the player is within reach
	left_bounds = self.position + Vector2(-125, 0)
	right_bounds = self.position + Vector2(125, 0)
	update_facing_direction()

func _physics_process(delta: float) -> void:
	handle_gravity(delta)
	change_direction() 
	check_attack_range() # Check if close enough to attack
	handle_movement(delta)
	update_animation()   # Update the sprite's animation frame
	look_for_player()

func look_for_player():
	# Only look for the player if we aren't currently attacking them
	if current_state != States.ATTACK:
		if ray_cast.is_colliding():
			var collider = ray_cast.get_collider()
			if collider == player:
				chase_player()
			elif current_state == States.CHASE:
				stop_chase()
		elif current_state == States.CHASE:
				stop_chase()

func chase_player()-> void:
	timer.stop()
	current_state = States.CHASE
	
func stop_chase()-> void:
	if timer.time_left <= 0:
		timer.start()

#function to handle transition to Attack State
func check_attack_range() -> void:
	if current_state == States.CHASE or current_state == States.ATTACK:
		var distance_to_player = global_position.distance_to(player.global_position)
		
		if distance_to_player <= attack_range:
			current_state = States.ATTACK
			if can_attack:
				perform_attack()
		elif current_state == States.ATTACK:
			# Player ran away, go back to chasing
			current_state = States.CHASE

# Handle the attack
func perform_attack() -> void:
	can_attack = false
	print("Attacking the player!")
	player.take_damage(10)
	# Wait for the cooldown to finish before attacking again
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func handle_movement(delta: float) -> void:
	var target_speed = 0
	
	# Determine speed based on state
	if current_state == States.WANDER:
		target_speed = SPEED
	elif current_state == States.CHASE:
		target_speed = CHASE_SPEED
	elif current_state == States.ATTACK:
		target_speed = 0 # Stop moving to attack
	
	# Apply horizontal movement
	velocity.x = move_toward(velocity.x, direction.x * target_speed, ACCELERATION * delta)
	
	move_and_slide()

# Function to manage which animation is playing
func update_animation() -> void:
	if current_state == States.ATTACK:
		sprite.play("attack")
	elif abs(velocity.x) > 5: # If moving fast enough, play run
		sprite.play("run")
	else: # If standing still, play idle
		sprite.play("idle")

func change_direction()-> void:
	if current_state == States.WANDER:
		if direction.x > 0: # Moving right
			if position.x >= right_bounds.x:
				direction = Vector2(-1, 0)
				update_facing_direction()
		else: # Moving left
			if position.x <= left_bounds.x:
				direction = Vector2(1, 0)
				update_facing_direction()
	elif current_state == States.CHASE or current_state == States.ATTACK:
		# Always face the player while chasing or attacking
		var dir_to_player = sign(player.global_position.x - global_position.x)
		if dir_to_player == 0:
			direction = Vector2(dir_to_player, 0)
			update_facing_direction()

func update_facing_direction() -> void:
	if direction.x > 0:
		sprite.flip_h = false 
		ray_cast.target_position = Vector2(125, 0)
	elif direction.x < 0:
		sprite.flip_h = true 
		ray_cast.target_position = Vector2(-125, 0)

func handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

func _on_timer_timeout() -> void:
	if current_state != States.ATTACK:
		current_state = States.WANDER
		
