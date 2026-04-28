extends Area2D

var balloon
signal wizzard_done

@export var dialogue_resource: DialogueResource
# Called when the node enters the scene tree for the first time.


func _ready() -> void:
	var main = get_parent()
	main.timer_restart.connect(reset)
	DialogueManager.dialogue_ended.connect(on_dialoge_end)
	speak()

func speak():
	balloon = DialogueManager.show_dialogue_balloon(dialogue_resource, "start", [self])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event) -> void:
	if event.is_action_pressed("stop_talk"):
		reset()
		on_dialoge_end(dialogue_resource)
	
	
func on_dialoge_end(_resource: DialogueResource):
	wizzard_done.emit()
	
func reset():
	if balloon:
			balloon.queue_free()
			await get_tree().process_frame
