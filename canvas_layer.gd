extends CanvasLayer

func _input(event: InputEvent) -> void:
	if $OnlinePanel.visible:
		return

	if not ParkourOnline.has_started_game:
		return

	if not event.is_action_pressed("restart"):
		return

	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit or focused is TextEdit:
		return

	get_viewport().set_input_as_handled()
	get_tree().paused = false
	get_tree().reload_current_scene()
