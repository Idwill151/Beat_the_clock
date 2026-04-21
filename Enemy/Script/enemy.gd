extends CharacterBody2D

@export var player: CharacterBody2D
@export var SPEED: int = 50
@export var CHASE_SPEED: int = 150
@export var ACCELERATION: int = 300
@export var parry_window: float = 0.5
# Attack Variables
@export var attack_range: float = 80.0
@export var attack_cooldown: float = 1.0
@export var attack_damage: int = 10 
@export var drop: PackedScene = preload("res://pick_up/pick_up.tscn")

var can_attack: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast: RayCast2D = $AnimatedSprite2D/RayCast2D
@onready var timer = $Timer 
@onready var hurtbox = $Hurtbox
@onready var health_bar = $Healthbar
# Weapon hitbox setup
@onready var weapon_hitbox = $WeaponHitbox
@onready var weapon_shape = $WeaponHitbox/WeaponShape

var health: int = 100
var max_health: int = 100
var min_health: int = 0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction: Vector2 = Vector2(1, 0) 
var right_bounds: Vector2
var left_bounds: Vector2

enum States {
	WANDER,
	CHASE,
	ATTACK,
	STAGGER,
	PARRY
}
var current_state = States.WANDER

func _ready() -> void:
	left_bounds = self.position + Vector2(-125, 0)
	right_bounds = self.position + Vector2(125, 0)
	update_facing_direction()
	health_bar.max_value = max_health
	health_bar.value = health
	weapon_hitbox.monitoring = false
	weapon_hitbox.body_entered.connect(_on_weapon_hitbox_body_entered)

func _physics_process(delta: float) -> void:
	handle_gravity(delta)
	
	if current_state == States.STAGGER:
		velocity.x = move_toward(velocity.x, 0, ACCELERATION * delta)
		move_and_slide()
		return
		
	change_direction() 
	look_for_player()
	check_attack_range()
	handle_movement(delta)
	update_animation()
	

func look_for_player():
	if current_state != States.ATTACK and current_state != States.STAGGER:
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

func check_attack_range() -> void:
	if current_state == States.CHASE or current_state == States.ATTACK:
	
		if not is_instance_valid(player):
			current_state = States.WANDER
			return
			
		var distance_to_player = global_position.distance_to(player.global_position)
		print("distance to player", distance_to_player,"state: ", current_state)
		if distance_to_player <= attack_range:
			if can_attack and current_state != States.ATTACK:
				perform_attack()
		elif current_state == States.ATTACK:
			current_state = States.CHASE
			
func perform_attack() -> void:
	can_attack = false
	current_state = States.ATTACK
	sprite.play("attack")
	
	# Wait for the animation wind-up 
	await get_tree().create_timer(0.3).timeout 
	
	if current_state == States.STAGGER:
		can_attack = true
		return
		
	weapon_hitbox.monitoring = true
	weapon_shape.disabled = false
	
	#Activate hit window
	await get_tree().create_timer(0.3).timeout
	
	
	weapon_shape.disabled = true 
	weapon_hitbox.monitoring = false
	
	if current_state == States.ATTACK:
		current_state = States.CHASE
		
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
	
	#await get_tree().create_timer(0.2).timeout 
	#weapon_hitbox.monitoring = false 
	
	#await get_tree().create_timer(0.2).timeout 
	
	#if current_state == States.ATTACK:
		#current_state = States.CHASE
		
	#await get_tree().create_timer(attack_cooldown).timeout
	#can_attack = true

func _on_weapon_hitbox_body_entered(body: Node2D) -> void:
	if body == player and body.has_method("take_damage"):
		body.take_damage(attack_damage)

func stagger(has_sheild: bool) -> void:
	#Check if getting parried by the shield
	if not has_sheild:
		print("Hit by something else, no stagger")
		return	
	else:
		print("Enemy got parried and is staggered!")
		current_state = States.STAGGER
		weapon_hitbox.monitoring = false 
	
	#Take damage when blocked by shield
		take_damage(25)
	
	if health <= 0:
		return
		
	sprite.modulate = Color(1, 0.3, 0.3) 
	
	var knockback_dir = -sign(player.global_position.x - global_position.x)
	velocity.x = knockback_dir * 300 
	velocity.y = -150 
	
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.3, 0.7), 0.1)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.4)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_OUT)
	
	await get_tree().create_timer(1.0).timeout
	
	sprite.modulate = Color(1, 1, 1) 
	current_state = States.CHASE
	can_attack = true

func handle_movement(delta: float) -> void:
	var target_speed = 0
	if current_state == States.WANDER:
		target_speed = SPEED
	elif current_state == States.CHASE:
		target_speed = CHASE_SPEED
	elif current_state == States.ATTACK:
		target_speed = 0 
	
	velocity.x = move_toward(velocity.x, direction.x * target_speed, ACCELERATION * delta)
	move_and_slide()

func update_animation() -> void:
	if current_state == States.ATTACK:
		pass 
	elif current_state == States.STAGGER:
		sprite.play("idle") 
	elif abs(velocity.x) > 5: 
		sprite.play("run")
	else: 
		sprite.play("idle")

func change_direction()-> void:
	if current_state == States.WANDER:
		if direction.x > 0: 
			if position.x >= right_bounds.x:
				direction = Vector2(-1, 0)
				update_facing_direction()
		else: 
			if position.x <= left_bounds.x:
				direction = Vector2(1, 0)
				update_facing_direction()
	elif current_state == States.CHASE or current_state == States.ATTACK:
		if is_instance_valid(player):
			var dir_to_player = sign(player.global_position.x - global_position.x)
			if dir_to_player != 0:
				direction = Vector2(dir_to_player, 0)
				update_facing_direction()
		else:
			#iF the player is dead wander.
			current_state = States.WANDER
		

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

func take_damage(amount:int) -> void:
	health -= amount
	print("Enemy took damage! Health: ", health)
	health_bar.value = health
	if health <= 0:
		die()
func parry() -> void:
	current_state = States.PARRY
	sprite.play("parry") 
	
	# Creating a temporary timer for the parry window
	get_tree().create_timer(parry_window).timeout.connect(_on_parry_window_closed)
	
	# Wait for the animation to finish
	await sprite.animation_finished
	
	if current_state == States.PARRY:
		current_state = States.CHASE

func _on_parry_window_closed() -> void:
	
	pass
#Triggered when a weapon hits the main body
func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attacks"):
		take_damage(7)


func _on_parrybox_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attacks"):
		parry()
func die():
	if drop:
		var drop_instance = drop.instantiate()
		drop_instance.global_position = global_position
		get_tree().current_scene.add_child(drop_instance)
	queue_free()
