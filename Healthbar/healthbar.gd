extends ProgressBar

var parent 
var max_value_amount
var min_value_amount



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parent = get_parent()
	max_value_amount = parent.max_health
	min_value_amount = parent.min_health
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		
