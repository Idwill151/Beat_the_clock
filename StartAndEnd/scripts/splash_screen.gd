extends Control
var started = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$theme.play()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and not started:
		started = true
		var anim = $time_animation
		anim.visible = true
		anim.play()
		$theme.stop()
		$restart.play()
		await anim.animation_finished
		$AnimationPlayer.play("fade_out")
		await $AnimationPlayer.animation_finished
		get_tree().change_scene_to_file("res://main/main.tscn")
