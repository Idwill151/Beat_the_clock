extends Node2D

signal timer_restart

var cur_level_root: Node = null
var cur_level_path = "res://level1/scenes/level_1.tscn"
var level1_path = "res://level1/scenes/level_1.tscn"
@onready var panel: Panel = $CanvasLayer/Panel
@onready var timer_label: Label = $CanvasLayer/Panel/timerLabel

var position_dict = {}

var time = 15

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cur_level_root = get_node("level")
	await load_level(cur_level_path)
	$Timer.wait_time = time
	$Timer.one_shot = true
	$Player.z_index = 10
	$Timer.start()
	$Timer.timeout.connect(_on_timer_timeout)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var remaining_time = int(ceil($Timer.time_left))
	timer_label.text = str(remaining_time)
	if remaining_time <= 10:
		timer_label.modulate = Color.RED
		#panel.modulate = Color(0.3, 0, 0, 0.8)# darker red panel

func _on_timer_timeout():
	timer_restart.emit()
	$Timer.wait_time = time
	$Timer.one_shot = true
	#Maybe clear dict is an artistic choice
	position_dict.clear()
	load_level(level1_path)
	timer_label.modulate = Color.WHITE
	$Timer.start()
# Called every frame. 'delta' is the elapsed time since the previous frame.

func load_level(level:String,_first_load = false):
	if cur_level_root:
		cur_level_root.queue_free()
	cur_level_path = level
	cur_level_root = load(level).instantiate()
	add_child(cur_level_root)
	await get_tree().process_frame
	cur_level_root.name = "level"
	_setup_level(cur_level_root)
		
func _setup_level(level_root:Node):
	var spawn = level_root.find_child("spawnPoint", true, false)
	if spawn:
		$Player.global_position = spawn.global_position
	else:
		push_error("PROBLEM WITH TEH SPAWN POINT")
	if level_root.has_signal("level_change"):
		level_root.level_change.connect(do_level_change)
	if position_dict.get(cur_level_path):
		#var cur_player = level_root.get_node("Player")
		$Player.global_position = position_dict[cur_level_path]
	
	var player = level_root.get_node_or_null("Player")
	if player:
		player.player_died.connect(_on_timer_timeout())
	#var enimies = level_root.get_node_or_null("enimies")
	#if enimies:
		#for enemy in enimies.get_children():
			#enemy.player_hit.connect(_player_died)
			
func do_level_change(dest:String,old_pos: Vector2):
	position_dict[cur_level_path] = old_pos
	load_level(dest)
