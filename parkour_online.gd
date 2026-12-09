extends Node

signal identification_finished

const LEADERBOARD := "fastest-runs"

var _identifying := false
var has_started_game := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Talo.process_mode = Node.PROCESS_MODE_ALWAYS


func _ensure_player() -> bool:
	if Talo.current_alias != null:
		return true

	if _identifying:
		await identification_finished
		return Talo.current_alias != null

	_identifying = true
	var signed_in := await _identify_installation()
	_identifying = false
	identification_finished.emit()
	return signed_in


func _identify_installation() -> bool:
	# Talo separates debug and release data. Give each build type its own ID.
	var path := "user://talo_player.cfg"
	if OS.has_feature("debug"):
		path = "user://talo_player_dev.cfg"

	var config := ConfigFile.new()
	var load_error := config.load(path)
	if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load the Talo player ID.")
		return false

	var player_id := str(config.get_value("player", "id", ""))
	if player_id.is_empty():
		player_id = Talo.players.generate_identifier()
		config.set_value("player", "id", player_id)
		if config.save(path) != OK:
			push_warning("Could not save the Talo player ID.")
			return false

	var alias := await Talo.players.identify("anonymous", player_id)
	if alias == null:
		push_warning("Talo could not identify this player.")
		return false
	return true


func record_finish(seconds: float, new_personal_best: bool) -> void:
	var player := Talo.current_alias
	if player == null:
		return

	Talo.events.track("Course finished", {
		"time_seconds": "%.2f" % seconds,
		"new_personal_best": str(new_personal_best),
	})
	Talo.events.flush()

	# Start the time submission independently of the coin request.
	_submit_fastest_run(seconds)

	var coins := await Talo.stats.track("gold-coins", 1.0)
	if coins == null or Talo.current_alias != player:
		return

	var result := await Talo.leaderboards.add_entry(
		"most-coins", coins.value, {"runner": player.display_name}
	)
	if not result.success:
		push_warning("Could not update the Most Coins leaderboard.")


func _submit_fastest_run(seconds: float) -> void:
	var result := await Talo.leaderboards.add_entry("fastest-runs", seconds)
	if not result.success:
		push_warning("Could not submit the finish time.")


func record_secret() -> void:
	if Talo.current_alias != null:
		Talo.events.track("Secret area found")
