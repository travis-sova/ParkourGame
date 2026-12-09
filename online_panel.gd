extends PanelContainer

@export var general_channel_id: int

var _chat_joined := false
var _auth_busy := false
var _sending_feedback := false
var _menu_page := -1 # -1 = main menu, 0 = Leaderboards, 1 = Feedback


func _ready() -> void:
	$VBoxContainer/LoginButton.pressed.connect(_on_login_pressed)
	$VBoxContainer/RegisterButton.pressed.connect(_on_register_pressed)
	$VBoxContainer/PlayButton.pressed.connect(_on_play_pressed)
	%SendFeedbackButton.pressed.connect(_on_send_feedback_pressed)
	%RefreshLeaderboardsButton.pressed.connect(_on_refresh_coins_pressed)
	%OnlineTabs.set_tab_title(1, "Feedback")
	%SendChatButton.pressed.connect(_on_send_chat_pressed)
	%FeedbackButton.pressed.connect(_on_feedback_pressed)
	%LeaderboardsButton.pressed.connect(_on_leaderboards_pressed)
	%LeaderboardBackButton.pressed.connect(_on_back_pressed)
	%FeedbackBackButton.pressed.connect(_on_back_pressed)
	%OnlineTabs.tabs_visible = false

	if ParkourOnline.has_started_game:
		%MenuBackdrop.hide()
		hide()
	else:
		_open_menu()

	Talo.players.identified.connect(_on_identified)
	Talo.channels.message_received.connect(_on_chat_message)

	%ChatPanel.hide()

	if ParkourOnline.has_started_game:
		hide()
	else:
		get_tree().paused = true
		_update_menu()

	if Talo.current_alias != null:
		_on_identified(Talo.current_alias)


func _update_menu() -> void:
	var signed_in := Talo.current_alias != null
	var page_open := signed_in and _menu_page >= 0
	%OnlineTabs.visible = page_open

	%Username.visible = not signed_in
	%Password.visible = not signed_in
	$VBoxContainer/LoginButton.visible = not signed_in
	$VBoxContainer/RegisterButton.visible = not signed_in

	$VBoxContainer/PlayButton.visible = signed_in and not page_open
	%FeedbackButton.visible = signed_in and not page_open
	%LeaderboardsButton.visible = signed_in and not page_open
	%OnlineTabs.visible = page_open
	$TabCenter.visible = page_open


func _on_feedback_pressed() -> void:
	_menu_page = 1
	%OnlineTabs.current_tab = _menu_page
	_update_menu()


func _on_leaderboards_pressed() -> void:
	_menu_page = 0
	%OnlineTabs.current_tab = _menu_page
	_update_menu()
	_on_refresh_coins_pressed()


func _on_back_pressed() -> void:
	_menu_page = -1
	_update_menu()


func _open_menu() -> void:
	get_tree().paused = true
	%MenuBackdrop.show()
	show()
	_on_back_pressed()


func _on_play_pressed() -> void:
	if Talo.current_alias == null:
		return

	ParkourOnline.has_started_game = true
	hide()
	%MenuBackdrop.hide()
	get_tree().paused = false


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not get_tree().paused:
		get_viewport().set_input_as_handled()
		_open_menu()


func _on_identified(player: TaloPlayerAlias) -> void:
	_chat_joined = false
	%ChatPanel.hide()
	%ChatLog.clear()
	%Status.text = "Signed in as %s" % player.display_name
	_update_menu()
	_join_general_chat()


func _on_login_pressed() -> void:
	if _auth_busy or Talo.current_alias != null:
		return

	_auth_busy = true
	var result := await Talo.player_auth.login(
		%Username.text.strip_edges(), %Password.text
	)
	_auth_busy = false

	if result.verification_required:
		%Status.text = "This account requires email verification."
	elif result.success:
		%Password.clear()
	else:
		%Status.text = "Could not log in. Check your username and password."


func _on_register_pressed() -> void:
	if _auth_busy or Talo.current_alias != null:
		return

	var username: String = %Username.text.strip_edges()
	if username.is_empty() or %Password.text.is_empty():
		%Status.text = "Enter a username and password."
		return

	_auth_busy = true
	var result := await Talo.player_auth.register(username, %Password.text)
	_auth_busy = false

	if result.success:
		%Password.clear()
	else:
		%Status.text = "Could not register. Check the username and password."


func _on_send_feedback_pressed() -> void:
	if not _require_login() or _sending_feedback:
		return

	var comment: String = %Feedback.text.strip_edges()
	if comment.is_empty():
		%Status.text = "Enter some feedback first."
		return

	_sending_feedback = true
	var result := await Talo.feedback.send("feedback", comment)
	_sending_feedback = false

	if result.success:
		if %Feedback.text.strip_edges() == comment:
			%Feedback.clear()
		%Status.text = "Feedback sent. Thanks!"
	else:
		%Status.text = "Could not send feedback. Try again."


func _on_refresh_coins_pressed() -> void:
	if not _require_login() or %RefreshLeaderboardsButton.disabled:
		return

	%RefreshLeaderboardsButton.disabled = true
	await _load_board("fastest-runs", "Fastest Runs", %TimeBoard, true)
	await _load_board("most-coins", "Most Coins", %CoinBoard, false)
	%RefreshLeaderboardsButton.disabled = false


func _load_board(
	board_id: String, title: String, output: RichTextLabel, is_time: bool
) -> void:
	output.clear()
	output.add_text(title + "\n")

	var page := await Talo.leaderboards.get_entries(board_id)
	if page == null:
		output.add_text("Could not load scores.")
		return
	if page.entries.is_empty():
		output.add_text("No scores yet.")
		return

	for entry in page.entries.slice(0, 10):
		var score_text := "%d coins" % int(entry.score)
		if is_time:
			score_text = "%.2f s" % entry.score

		output.add_text("%d. %s — %s\n" % [
			entry.position + 1, entry.player_alias.display_name, score_text
		])


func _join_general_chat() -> void:
	if general_channel_id <= 0:
		%Status.text = "Set General Channel ID on OnlinePanel."
		return

	var channel := await Talo.channels.join(general_channel_id)
	_chat_joined = channel != null

	if not _chat_joined:
		var subscriptions := await Talo.channels.get_subscribed_channels()
		for subscription in subscriptions:
			if subscription.id == general_channel_id:
				_chat_joined = true
				break

	%ChatPanel.visible = _chat_joined
	if not _chat_joined:
		%Status.text = "Signed in, but could not join General chat."


func _on_send_chat_pressed() -> void:
	if not _require_login():
		return
	if not _chat_joined:
		%Status.text = "Join General chat first."
		return

	var message: String = %ChatInput.text.strip_edges()
	if message.is_empty():
		return

	Talo.channels.send_message(general_channel_id, message)
	%ChatInput.clear()


func _on_chat_message(
	channel: TaloChannel, sender: TaloPlayerAlias, message: String
) -> void:
	if _chat_joined and channel.id == general_channel_id:
		%ChatLog.add_text("%s: %s\n" % [sender.display_name, message])

func _require_login() -> bool:
	if Talo.current_alias != null:
		return true
	%Status.text = "Log in to use this feature."
	return false
