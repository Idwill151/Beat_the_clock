extends Node2D
var buttons
var answer = ["red","green","blue","white"]
var button_order = ["blue","green","red","white"]
var current_buttons = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	buttons = get_node("buttons")
	if buttons:
		var buttons_children = buttons.get_children()
		for i in range(4):
			buttons_children[i].set_color(button_order[i])
			buttons_children[i].pressed.connect(_button_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _button_pressed(color:String):
	current_buttons.append(color)
	if current_buttons.size() == 4:
		print(current_buttons)
		if answer == current_buttons:
			do_win()
		else:
			for button in buttons.get_children():
				button.change_sprite(false)
			current_buttons.clear()

func do_win():
	print("good job sport you win")
