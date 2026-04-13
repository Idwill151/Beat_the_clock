extends Node2D


@onready var ball = $Ball

@onready var angle_slider = $UI/AngleSlider
@onready var speed_slider = $UI/SpeedSlider
@onready var launch_button = $UI/LaunchButton
@onready var parabola_curve = $UI/ParabolaCurve
@onready var equation_label = $UI/EquationLabel
# Angle and speed of the ball
var launch_angle: float = 45.0
var launch_speed: float = 600.0

# Where the ball starts when we drop it
var ball_spawn_position: Vector2 = Vector2(-300, -100)
# Ball respawn variables
var ball_launched: bool = false
var check_timer: float = 0.0
var check_delay: float = 2.0  


var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity") * 1.0
func update_equation_display() -> void:
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed *cos(angle_rad)
	var a = (0.5 * gravity) / (v_x * v_x)
	var c = ball_spawn_position.y
	
	var a_rounded = snappedf(a, 0.001)
	var c_rounded = snappedf(c, 0.1)
	
	equation_label.text = "y = %.3fx² + %.1f" %[a_rounded, c_rounded]
	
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
func _ready() -> void:
	# 1. Connect the UI signals so they run code when changed
	angle_slider.value_changed.connect(_on_angle_changed)
	speed_slider.value_changed.connect(_on_speed_changed)
	
	# 2. Grab initial slider values
	launch_angle = angle_slider.value
	launch_speed = speed_slider.value
	
	# 3. Freeze the ball initially
	ball.global_position = ball_spawn_position
	ball.freeze = true 
	
	# 4. Draw the first predictive trajectory curve
	draw_trajectory()

func draw_trajectory() -> void:
	var points = PackedVector2Array()
	
	var angle_rad = deg_to_rad(launch_angle)
	
	# Calculate how much speed goes RIGHT (X) and how much goes UP (Y)
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad) 
	
	# Simulate the physics step-by-step to draw the predictive line
	var time_step = 0.05
	var max_time = 3.0 
	
	for i in range(max_time / time_step):
		var t = i * time_step
		var point_x = ball_spawn_position.x + (v_x * t)
		
		# THE  EQUATION: y = y0 + Vyt + 0.5 * g * t^2
		var point_y = ball_spawn_position.y + (v_y * t) + (0.5 * gravity * t * t)
		
		points.append(Vector2(point_x, point_y))
		
		# Stop drawing the line if it goes way off the bottom of the screen
		if point_y > 600:
			break
			
	# Update visual line 
	draw_parabola_curve()

func _on_angle_changed(value: float) -> void:
	launch_angle = value
	draw_trajectory()
	

func _on_speed_changed(value: float) -> void:
	launch_speed = value
	draw_trajectory()

func _on_launch_button_pressed() -> void:
	print("Ball Launched!")
	ball_launched = true
	check_timer = 0.0
	# Reset the ball to the start
	ball.freeze = true 
	ball.linear_velocity = Vector2.ZERO 
	ball.angular_velocity = 0.0
	ball.global_position = ball_spawn_position
	
	# Calculate final launch forces
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad)
	
	# Unfreeze 
	ball.freeze = false
	ball.sleeping = false
	# This applies the mathematical force to the physical Godot ball
	ball.linear_velocity = Vector2(v_x, v_y)
func _process(delta: float) -> void:
	if not ball_launched:
		return
	check_timer += delta
	if check_timer < check_delay:
		return
	if ball.linear_velocity.length() < 10.0:
		print("Missed")
		respawn_ball()
	if ball.global_position.y > 700:
		print("Fell off")
		respawn_ball()
func respawn_ball()-> void:
	ball_launched = false
	check_timer = 0.0
	
	ball.freeze = true
	ball.linear_velocity = Vector2.ZERO
	ball.angular_velocity = 0.0
	ball.global_position = ball_spawn_position
	
	var ball_mesh = ball.get_node("MeshInstance2D")
	if ball_mesh:
		ball_mesh.modulate = Color(1,1,1)
func _on_goal_body_entered(body: Node2D) -> void:
	# Check if the object that entered the goal is our Ball
	if body == ball:
		ball_launched = false
		print("SUCCESS! The player solved the math puzzle!")
		
		# 1. Stop the ball so it doesn't keep falling
		ball.freeze = true
		ball.linear_velocity = Vector2.ZERO
		
		# 2. Change the ball's color to green to show they won!
		var ball_mesh = ball.get_node("MeshInstance2D") 
		if ball_mesh:
			ball_mesh.modulate = Color(0, 1, 0)
		
		# 3. Transition back to the main game after 2 seconds
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://main/main.tscn")
