extends AudioStreamPlayer

signal track_changed(filename: String)

@export var tracks: Array[AudioStream] = []
@export var secret_track: AudioStream

var current_filename := ""
var track_index := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	tracks.shuffle()
	finished.connect(_play_next_track)
	_play_next_track()


func _play_next_track() -> void:
	if tracks.is_empty():
		return

	track_index = (track_index + 1) % tracks.size()
	_play_track(tracks[track_index])


func play_secret_track() -> void:
	if secret_track == null:
		return
	if stream == secret_track and playing:
		return

	_play_track(secret_track)


func _play_track(track: AudioStream) -> void:
	stream = track
	current_filename = track.resource_path.get_file()
	play()
	track_changed.emit(current_filename)
