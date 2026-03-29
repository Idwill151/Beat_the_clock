extends Node2D

var cur_level_root: Node = null
var level1_path = "res://level1/scenes/level_1.tscn"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cur_level_root = get_node("level1")
	await load_level(level1_path)
	$Timer.wait_time = 5
	$Timer.one_shot = true
	$Timer.start()
	$Timer.timeout.connect(_on_timer_timeout)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_timer_timeout():
	print("Timeout and restart evel")
# Called every frame. 'delta' is the elapsed time since the previous frame.

func load_level(level:String,_first_load = false):
	$Timer.wait_time = 5
	$Timer.one_shot = true
	$Timer.start()
	
	if cur_level_root:
		cur_level_root.queue_free()
	var level_path = level
	
	cur_level_root = load(level_path).instantiate()
	add_child(cur_level_root)
	cur_level_root.name = "level1"
	_setup_level(cur_level_root)
		
func _setup_level(level_root:Node):
	if level_root.has_signal("level_change"):
		level_root.level_change.connect(do_level_change)
	else:
		print("NHAA")
	#var player = level_root.get_node_or_null("Player")
	#if player:
		#player.next_level.connect(_next_level_move)
		#player.died.connect(_player_died)
	#var enimies = level_root.get_node_or_null("enimies")
	#if enimies:
		#for enemy in enimies.get_children():
			#enemy.player_hit.connect(_player_died)
			
func do_level_change(dest:String):
	print("recied")
	load_level(dest)
