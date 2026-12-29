extends State

@export var movement: MovementProfile

func id() -> State.Id:
	return State.Id.RUN

func physics_update(delta: float) -> State.Id:
	character.move_horizontal(character.intent.direction, movement, delta)
	character.face(character.intent.direction)

	if not character.is_on_floor():
		return State.Id.FALL
	if character.intent.consume_recent_jump():
		return State.Id.JUMP
	if character.intent.wants_attack:
		return State.Id.ATTACK
	if character.velocity.x == 0:
		return State.Id.IDLE

	return State.Id.NONE
