extends Node2D
var a_active = true
signal level_change

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var door = get_node("Door")
	if door:
		door.change_level.connect(leave_room)
	
	for node in $a_platforms.get_children():
		node.color = Color("d41159")
	for node in $b_platforms.get_children():
		node.color = Color("1a85ff")
		node.change_transparancy(false)
		$bridge.collision_enabled = false
		$bridge.visible = false
		
	
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		switch_blocks()

func switch_blocks():
	if a_active:
		for node in $a_platforms.get_children():
			node.change_transparancy(false)
		for node in $b_platforms.get_children():
			node.change_transparancy(true)
	else:
		for node in $a_platforms.get_children():
			node.change_transparancy(true)
		for node in $b_platforms.get_children():
			node.change_transparancy(false)
	a_active = not a_active
	

	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		$axe_part.queue_free()
		$bridge.visible = true
		$bridge.collision_enabled = true

func leave_room(dest:String,old_pos: Vector2):
	emit_signal("level_change",dest,old_pos)
