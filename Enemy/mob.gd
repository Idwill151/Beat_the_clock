extends CharacterBody2D
const SPEED = 100.0
const JUMP_VELOCITY = -400.0
var direction = -1
var max_health = 25
var health = 25
@onready var healthbar: ProgressBar = $Healthbar

@export var patrol_anim: String = "patrol"
@export var chase_anim: String = "chase"
@export var attack_anim: String = "attack"
@export var die_anim: String = "die"

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

enum State{PATROL,CHASE,ATTACK,DIE}

var prev_state = null
var state = State.PATROL
var player = null


func _ready() -> void:
	$walkTimer.wait_time = 1.5
	$walkTimer.one_shot = true
	$walkTimer.start()
	$walkTimer.timeout.connect(_on_timer_timeout)
	$Healthbar.value = max_health


func _physics_process(delta: float) -> void:
	
	if state != prev_state:
		on_state_change(state)
		prev_state = state #may cause issue
	match state:
		State.PATROL:
			patrol()
		State.CHASE:
			chase()
		State.ATTACK:
			attack()
		State.DIE:
			die()

func on_state_change(new_state: State):
	match new_state:
		State.PATROL:
			play_anim(patrol_anim)
		State.CHASE:
			play_anim(chase_anim)
		State.ATTACK:
			play_anim(attack_anim)
		State.DIE:
			play_anim(die_anim)
		
func patrol():
	velocity.x = direction * SPEED
	move_and_slide()
	
	if is_on_wall():
		direction *= -1

func chase():
	if player:
		var dir = sign(player.global_position.x - global_position.x)
		if dir != direction:
			_flip_dir()
			velocity.x = dir * SPEED * 1.5
		move_and_slide()
	
func attack():
	pass 
	
	
func die():
	queue_free()
	
	
func _on_timer_timeout():
	if state == State.PATROL:
		_flip_dir()
		$walkTimer.start()
		
func _flip_dir():
	direction *= -1
	animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h
	

	
func play_anim(anim_name: String):
	if animated_sprite_2d.animation != anim_name:
		animated_sprite_2d.play(anim_name)


func take_damage(amount:int) -> void:
	health -= amount
	#print("Enemy took damage! Health: ", health)
	$Healthbar.value = health
	if health <= 0:
		state = State.DIE

func _on_begin_chase_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		state = State.CHASE
		player = body
	
func _on_end_chase_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		state = State.PATROL

func _on_attack_range_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		state = State.ATTACK

func _on_attack_range_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		state  = State.CHASE


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attacks"):
		take_damage(7)
		
