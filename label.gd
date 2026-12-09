extends Label


func _ready() -> void:
	Music.track_changed.connect(_show_track)
	_show_track(Music.current_filename)


func _show_track(filename: String) -> void:
	text = "Now playing: " + filename
