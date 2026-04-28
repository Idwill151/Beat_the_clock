extends Node2D

var yappable = false
var player: Node2D = null
var in_conversation = false
var first_time = true
var balloon
@export var dialogue_resource: DialogueResource
# Called when the node enters the scene tree for the first time.


func _ready() -> void:
	DialogueManager.dialogue_started.connect(_starting_convo)
	DialogueManager.dialogue_ended.connect(on_dialoge_end)
	var main = get_parent()
	var root = main.get_parent()
	player = root.get_node("Player")#hard code
	main.timer_restart.connect(reset)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event) -> void:
	if yappable and not in_conversation and event.is_action_pressed("talk"):
		balloon = DialogueManager.show_dialogue_balloon(dialogue_resource, "start", [self])


func _starting_convo(_resource: DialogueResource):
	if _resource == dialogue_resource:
		in_conversation = true
		if player:
			#print_debug("Chnage is a coming")
			player.can_move = false
	
func on_dialoge_end(_resource: DialogueResource):
	if player:
		player.can_move = true
	in_conversation = false
	balloon = null


func _on_body_entered(body: Node2D) -> void:
	if(body.name == "Player"):
		yappable = true


func _on_body_exited(body: Node2D) -> void:
	if(body.name == "Player"):
		yappable = false # Replace with function body.
		
func reset_dialouge():
	player.can_move = true
	yappable = false
	in_conversation = false

func reset():
	if balloon:
		balloon.queue_free()
		await get_tree().process_frame
	reset_dialouge()
