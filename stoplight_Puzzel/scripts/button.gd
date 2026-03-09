extends Node2D
@onready var sprite_2d: Sprite2D = $Sprite2D
var color = ""
var button_pressed_down = false

signal pressed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_color(col:String):
	color = col
	change_sprite(false)
	
func change_sprite(button_pressed:bool) -> void:
	button_pressed_down = button_pressed
	var file_name = "res://stoplight_Puzzel/sprite/button/"
	file_name += color + "_button"
	if button_pressed:
		file_name += "_pressed"
	file_name += ".png"
	$Sprite2D.texture = load(file_name)

func _on_area_2d_body_entered(body: Node2D) -> void:
	
	if not button_pressed_down:
		change_sprite(true)
		emit_signal("pressed",color)
