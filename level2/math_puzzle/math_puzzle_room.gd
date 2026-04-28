extends Node2D
signal level_change
signal timer_restart

@onready var ball = $Ball

@onready var main_slider = $UI/MainSlider
@onready var mode_label = $UI/ModeLabel
@onready var parabola_curve = $UI/ParabolaCurve
@onready var equation_label = $UI/EquationLabel

var ball_spawn_position: Vector2
#PickUp 
@export var pickup_scene: PackedScene
# Angle and speed of the ball
var launch_angle: float = 45.0
var launch_speed: float = 600.0

# Angle Modes
var current_mode: int = 0

# Where the ball starts when we drop it

# Ball respawn variables
var ball_launched: bool = false
var check_timer: float = 0.0
var check_delay: float = 2.0  


var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity") * 1.0



func _process(delta: float) -> void:
	
	_handle_keyboard_input(delta)
	
	if not ball_launched:
		return
		
	if Input.is_key_pressed(KEY_R):
		#print("Manual Reset")
		respawn_ball()
		return
		
	check_timer += delta
	if check_timer < check_delay:
		return
	
	if ball.linear_velocity.length() < 30.0:
		#print("Missed - Ball stopped moving")
		respawn_ball()
		
	
	if ball.global_position.y > 500:
		#print("Fell off screen")
		respawn_ball()
		
func _ready() -> void:
	var main = get_parent()
	main.timer_restart.connect(reset)
	var door = get_node("Door")
	if door:
		door.change_level.connect(leave_room)
		
	# Setting the single slider mode
	_set_slider_mode(0)
	
	ball_spawn_position = ball.global_position
	
	ball.freeze = true 
	
	# Draw the first predictive trajectory curve
	draw_trajectory()
		
func update_equation_display() -> void:
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed *cos(angle_rad)
	var a = (0.5 * gravity) / (v_x * v_x)
	var c = ball_spawn_position.y
	
	var a_rounded = snappedf(a, 0.001)
	var c_rounded = snappedf(c, 0.1)
	
	if c_rounded < 0:
		equation_label.text = "y = %.3fx² - %.1f" % [a_rounded, abs(c_rounded)]
	else:
		equation_label.text = "y = %.3fx² + %.1f" % [a_rounded, c_rounded]
		
func draw_parabola_curve() -> void:
	var points = PackedVector2Array()
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed *cos(angle_rad)
	# Derive a from the equation
	var a = (0.5 * gravity) / (v_x * v_x)
	var c = ball_spawn_position.y
	
	#Draw the curve 
	var screen_width = get_viewport().get_visible_rect().size.x
	var step = 10
	
	for x_pixel in range(0, screen_width, step):
		# Shift x relative to ball spawn
		var x = x_pixel - (screen_width/2.0)
		#The equation : y = ax^2 +c
		var y = a*x*x+c
		
		points.append(Vector2(x_pixel,y))
		parabola_curve.points = points 
		update_equation_display()


func draw_trajectory() -> void:
	var points = PackedVector2Array()
	
	var angle_rad = deg_to_rad(launch_angle)
	
	
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad) 
	
	# Simulate the physics step-by-step to draw the predictive line
	var time_step = 0.05
	var max_time = 3.0 
	
	for i in range(max_time / time_step):
		var t = i * time_step
		var point_x = ball_spawn_position.x + (v_x * t)
		
		# The equation: y = y0 + Vyt + 0.5 * g * t^2
		var point_y = ball_spawn_position.y + (v_y * t) + (0.5 * gravity * t * t)
		
		points.append(Vector2(point_x, point_y))
		
		# Stop drawing the line if it goes way off the bottom of the screen
		if point_y > 600:
			break
			
	# Update visual line 
	draw_parabola_curve()

func respawn_ball()-> void:
	ball_launched = false
	check_timer = 0.0
	
	ball.freeze = true
	ball.linear_velocity = Vector2.ZERO
	ball.angular_velocity = 0.0
	ball.global_position = ball_spawn_position
	
	var ball_mesh = ball.get_node("Sprite2D")
	if ball_mesh:
		ball_mesh.modulate = Color(1,1,1)
func _on_goal_body_entered(body: Node2D) -> void:
	# Check if the object that entered the goal is our Ball
	if body == ball:
		ball_launched = false
		#print("SUCCESS! The player solved the math puzzle!")
		
		# Stop the ball so it doesn't keep falling
		#ball.freeze = true
		ball.linear_velocity = Vector2.ZERO
		
		#  Change the ball's color to green to show they won!
		var ball_mesh = ball.get_node("Sprite2D") 
		if ball_mesh:
			ball_mesh.modulate = Color(0, 1, 0)
		
		# Pick up logic 
		if pickup_scene:
			#print("pickup")
			var pickup = pickup_scene.instantiate()
			# Set the spawn position 
			pickup.global_position = Vector2(ball.global_position.x -400, 455.0) 
			
			call_deferred("add_child",pickup)
			
		#  Transition back to the main game after 3 seconds
		#await get_tree().create_timer(3.0).timeout
		#get_tree().change_scene_to_file("res://main/main.tscn")
func _handle_keyboard_input(delta: float) -> void:
	if ball_launched:
		return
	
	var adjustment_speed = 0.0
	
	if Input.is_key_pressed(KEY_PERIOD):
		adjustment_speed = 50.0 if current_mode == 0 else 300.0
	elif Input.is_key_pressed(KEY_COMMA):
		adjustment_speed = -50.0 if current_mode == 0 else -300.0
	
	if adjustment_speed != 0.0:
		main_slider.value += adjustment_speed * delta
		
		if current_mode == 0:
			# Clamp limits the angle between 0 (straight right) and 89 (straight up)
			launch_angle = clamp(main_slider.value, 0.0, 90.0)
			main_slider.value = launch_angle # Keeps the slider perfectly synced
		else:
			launch_speed = main_slider.value
		
		draw_trajectory()
		
	if Input.is_action_just_pressed("puzzle_launch"):
		launch_ball()
		
	
func _set_slider_mode(mode:int) -> void:
	current_mode = mode
	if mode == 0:
		main_slider.min_value = 0.0
		main_slider.max_value = 90.0
		main_slider.value = launch_angle
		if mode_label: mode_label.text = ""
	else:
		main_slider.min_value = 100.0
		main_slider.max_value = 1500.0
		main_slider.value = launch_speed
		if mode_label: mode_label.text = ""
		
func launch_ball() -> void:
	#print("Ball Launched!")
	ball_launched = true
	check_timer = 0.0
	
	ball.freeze = true 
	ball.linear_velocity = Vector2.ZERO 
	ball.angular_velocity = 0.0
	ball.global_position = ball_spawn_position
	
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad)
	
	ball.freeze = false
	ball.sleeping = false
	ball.linear_velocity = Vector2(v_x, v_y)

func _on_pressure_plate_body_entered(body: Node2D) -> void:
	if body.name == "PushBlock":
		_set_slider_mode(1)


func _on_pressure_plate_body_exited(body: Node2D) -> void:
	if body.name == "PushBlock":
		_set_slider_mode(0)

func leave_room(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest,old_pos)

func reset():
	timer_restart.emit()
