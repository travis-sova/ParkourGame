extends CharacterBody3D

const MOVE_SPEED := 5.0
const SAND_SPEED := 2.6
const GROUND_ACCELERATION := 36.0
const ICE_ACCELERATION := 5.0
const AIR_ACCELERATION := 12.0
const JUMP_SPEED := 4.5
const GRAVITY := 9.8
const FALL_LIMIT := -8.0
var secret_song_triggered := false
var movement_yaw := 0.0

@onready var ground_probe: RayCast3D = $GroundProbe

@onready var locomotion: AnimationPlayer = $Sketchfab_Scene/Locomotion

var move_speed := MOVE_SPEED


func _physics_process(delta: float) -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var typing := focused is LineEdit or focused is TextEdit
	var direction := Vector2.ZERO

	if not typing:
		direction = Input.get_vector(
			"move_left", "move_right", "move_forward", "move_back"
		)
	var acceleration := AIR_ACCELERATION

	if is_on_floor():
		var ground := ground_probe.get_collider() as Node
		move_speed = MOVE_SPEED
		acceleration = GROUND_ACCELERATION

		if ground != null:
			if ground.is_in_group("sand"):
				move_speed = SAND_SPEED
			elif ground.is_in_group("ice"):
				acceleration = ICE_ACCELERATION

		velocity.y = 0.0
		if not typing and Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_SPEED
	else:
		velocity.y -= GRAVITY * delta

	var move_input := Vector3(direction.x, 0.0, direction.y)
	var move_world := move_input.rotated(Vector3.UP, movement_yaw)
	var desired_velocity := Vector2(move_world.x, move_world.z) * move_speed

	var horizontal := Vector2(velocity.x, velocity.z)
	horizontal = horizontal.move_toward(desired_velocity, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y

	move_and_slide()

	var clip: StringName = &"idle"
	if not is_on_floor():
		clip = &"jump"
	elif direction.length_squared() > 0.01:
		clip = &"walk"

	if locomotion.assigned_animation != clip:
		locomotion.play(clip, 0.1)

	var in_secret_drop := (
		absf(global_position.x) < 3.5
		and global_position.z > 2.0
		and global_position.z < 44.0
	)

	if in_secret_drop and is_on_floor() and not secret_song_triggered:
		ground_probe.force_raycast_update()
		var floor_body := ground_probe.get_collider() as Node

		if floor_body != null and floor_body.is_in_group("land"):
			secret_song_triggered = true
			ParkourOnline.record_secret()
			Music.play_secret_track()
			get_tree().current_scene.call(
				"update_discord_presence", "Found a secret area", "Taking a detour"
			)
			$"../SubViewport/VideoStreamPlayer".play()

			var model: Node3D = $Sketchfab_Scene
			var turn := create_tween().set_parallel(true)
			turn.tween_property(
				model, "rotation:y", model.rotation.y + PI / 2.0, 0.45
			)
			turn.tween_property(self, "movement_yaw", PI / 2.0, 0.45)

			var camera := get_viewport().get_camera_3d()
			if camera != null and camera.has_method("turn_left"):
				camera.call("turn_left")

	var fall_limit := -55.0 if in_secret_drop or secret_song_triggered else FALL_LIMIT
	if global_position.y < fall_limit:
		get_tree().reload_current_scene()
