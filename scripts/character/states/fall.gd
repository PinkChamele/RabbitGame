extends State

@export var movement: MovementProfile
@export var jump: JumpProfile

var coyote_frame: int = FrameConstants.NEVER

func enter(from: State.Id) -> void:
	coyote_frame = Engine.get_physics_frames() if from != State.Id.JUMP else FrameConstants.NEVER

func id() -> State.Id:
	return State.Id.FALL

func physics_update(delta: float) -> State.Id:
	var coyote_allowed = Engine.get_physics_frames() - coyote_frame <= jump.coyote_frames

	character.move_horizontal(character.intent.direction, movement, delta)
	character.face(character.intent.direction)
	character.apply_gravity(delta, jump.fall_gravity_scale)
	character.velocity.y = min(character.velocity.y, jump.max_fall_speed)

	if coyote_allowed and character.intent.consume_recent_jump():
		return State.Id.JUMP
	if not character.is_on_floor():
		return State.Id.NONE
	if character.velocity.x != 0:
		return State.Id.RUN
	return State.Id.IDLE
