extends Node2D

var yappable = false
var player: Node2D = null
var in_conversation = false
var first_time = true

@export var dialogue_resource: DialogueResource
# Called when the node enters the scene tree for the first time.


func _ready() -> void:
	DialogueManager.dialogue_started.connect(_starting_convo)
	DialogueManager.dialogue_ended.connect(on_dialoge_end)
	pass
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event) -> void:
	if yappable and not in_conversation and event.is_action_pressed("talk"):
		DialogueManager.show_dialogue_balloon(dialogue_resource, "start", [self])


func _starting_convo(_resource: DialogueResource):
	in_conversation = true
	if player:
		player.can_move = false
	
func on_dialoge_end(_resource: DialogueResource):
	if player:
		player.can_move = true
	in_conversation = false


func _on_body_entered(body: Node2D) -> void:
	if(body.name == "Player"):
		yappable = true
		player = body


func _on_body_exited(body: Node2D) -> void:
	if(body.name == "Player"):
		yappable = false # Replace with function body.
		player = null
	
