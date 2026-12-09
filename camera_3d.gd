extends Camera3D

@export var target: Node3D

var orbit_yaw := 0.0


func turn_left() -> void:
	create_tween().tween_property(self, "orbit_yaw", PI / 2.0, 0.45)


func _process(_delta: float) -> void:
	if not is_instance_valid(target):
		return

	var focus := target.global_position
	var camera_offset := Vector3(1, 2.5, 3.0).rotated(Vector3.UP, orbit_yaw)
	var aim_offset := Vector3(0.0, 0.0, -3.0).rotated(Vector3.UP, orbit_yaw)

	global_position = focus + camera_offset
	look_at(focus + aim_offset)
