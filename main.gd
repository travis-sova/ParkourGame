extends Node3D

const SAVE_PATH := "user://parkour.cfg"
const DISCORD_APP_ID := 1575672289683579050

var elapsed := 0.0
var best_time := 0.0
var gold_coins := 0

@onready var run_stats: Label = $CanvasLayer/RunStats
@onready var finish_label: Label = $CanvasLayer/FinishLabel


func _ready() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		gold_coins = int(save.get_value("progress", "gold_coins", 0))
		best_time = float(save.get_value("progress", "best_time", 0.0))

	_update_run_stats()
	
	var loader := get_node_or_null("/root/DiscordRPCLoader")
	if loader != null:
		loader.process_mode = Node.PROCESS_MODE_ALWAYS

	DiscordRPC.app_id = DISCORD_APP_ID
	update_discord_presence("Running the obstacle course", "Time trial")


func _process(delta: float) -> void:
	elapsed += delta
	_update_run_stats()


func _update_run_stats() -> void:
	var best_text := "—"
	if best_time > 0.0:
		best_text = "%.2f s" % best_time

	run_stats.text = "Time  %.2f s    Best  %s    Gold  %d" % [
		elapsed, best_text, gold_coins
	]


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body != $Player or get_tree().paused:
		return

	gold_coins += 1
	var finish_title := "Course complete!"
	var new_personal_best := best_time == 0.0 or elapsed < best_time

	if new_personal_best:
		best_time = elapsed
		finish_title = "New best time!"

	var save := ConfigFile.new()
	save.set_value("progress", "gold_coins", gold_coins)
	save.set_value("progress", "best_time", best_time)
	if save.save(SAVE_PATH) != OK:
		push_warning("Could not save Parkour Game progress.")

	_update_run_stats()
	finish_label.text = "%s\n+1 gold coin\nTime: %.2f s | Best: %.2f s\nPress R to restart" % [
		finish_title, elapsed, best_time
	]
	finish_label.show()
	# Ratelimit ei taha lasta seda läbi eriti
	update_discord_presence("Course complete!", "Finish time: %.2f s" % elapsed)
	ParkourOnline.record_finish(elapsed, new_personal_best)
	get_tree().paused = true


func update_discord_presence(details: String, status: String) -> void:
	DiscordRPC.details = details
	DiscordRPC.state = status
	DiscordRPC.refresh()
