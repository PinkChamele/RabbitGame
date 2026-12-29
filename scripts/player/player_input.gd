class_name PlayerInput
extends Intent

@export var jump_buffer_frames: int

var _wants_jump_frame: int = FrameConstants.NEVER

func update() -> void:
	var wants_jump = Input.is_action_just_pressed("jump")

	holds_jump = Input.is_action_pressed("jump")
	wants_attack = Input.is_action_just_pressed("attack")
	direction = Input.get_axis("move_left", "move_right")

	if wants_jump: _wants_jump_frame = Engine.get_physics_frames()

func consume_recent_jump() -> bool:
	var has_recent_jump = Engine.get_physics_frames() - _wants_jump_frame <= jump_buffer_frames
	_wants_jump_frame = FrameConstants.NEVER

	return has_recent_jump
