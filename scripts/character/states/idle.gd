extends State

@export var movement: MovementProfile

func id() -> State.Id:
	return State.Id.IDLE

func physics_update(delta: float) -> State.Id:
	character.move_horizontal(0, movement, delta)

	if not character.is_on_floor():
		return State.Id.FALL
	if character.intent.consume_recent_jump():
		return State.Id.JUMP
	if character.intent.wants_attack:
		return State.Id.ATTACK
	if character.intent.direction != 0:
		return State.Id.RUN

	return State.Id.NONE
