extends Node2D

@onready var trajectory_line = $CurveVisual
@onready var ball = $Ball

# We look for the newly renamed UI nodes
@onready var angle_slider = $UI/AngleSlider
@onready var speed_slider = $UI/SpeedSlider
@onready var launch_button = $UI/LaunchButton

# The Math Equation Variables! (Angle and Speed)
var launch_angle: float = 45.0
var launch_speed: float = 600.0

# Where the ball starts when we drop it
var ball_spawn_position: Vector2 = Vector2(-300, -100)

# Grab Godot's built-in gravity to ensure our math matches the physics engine exactly
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity") * 1.0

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
	
	# Math requires radians, not degrees
	var angle_rad = deg_to_rad(launch_angle)
	
	# Calculate how much speed goes RIGHT (X) and how much goes UP (Y)
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad) # Negative because Y goes down in Godot
	
	# Simulate the physics step-by-step to draw the predictive line
	var time_step = 0.05
	var max_time = 3.0 # Draw for 3 seconds of flight
	
	for i in range(max_time / time_step):
		var t = i * time_step
		var point_x = ball_spawn_position.x + (v_x * t)
		
		# THE NEW EQUATION: y = y0 + Vyt + 0.5 * g * t^2
		var point_y = ball_spawn_position.y + (v_y * t) + (0.5 * gravity * t * t)
		
		points.append(Vector2(point_x, point_y))
		
		# Stop drawing the line if it goes way off the bottom of the screen
		if point_y > 600:
			break
			
	# Update visual line (Notice we no longer update a collision shape!)
	trajectory_line.points = points

func _on_angle_changed(value: float) -> void:
	launch_angle = value
	draw_trajectory()

func _on_speed_changed(value: float) -> void:
	launch_speed = value
	draw_trajectory()

func _on_launch_button_pressed() -> void:
	print("Ball Launched!")
	# Reset the ball to the start
	ball.freeze = true 
	ball.linear_velocity = Vector2.ZERO 
	ball.angular_velocity = 0.0
	ball.global_position = ball_spawn_position
	
	# Calculate final launch forces
	var angle_rad = deg_to_rad(launch_angle)
	var v_x = launch_speed * cos(angle_rad)
	var v_y = -launch_speed * sin(angle_rad)
	
	# Unfreeze and shoot!
	ball.freeze = false
	ball.sleeping = false
	# This applies the mathematical force to the physical Godot ball
	ball.linear_velocity = Vector2(v_x, v_y)

func _on_goal_body_entered(body: Node2D) -> void:
	# Check if the object that entered the goal is our Ball
	if body == ball:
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
