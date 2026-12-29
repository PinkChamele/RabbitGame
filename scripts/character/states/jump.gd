extends State

@export var movement: MovementProfile
@export var jump: JumpProfile

func id() -> State.Id:
	return State.Id.JUMP

func enter(_from: State.Id) -> void:
	character.velocity.y = jump.jump_velocity

func physics_update(delta: float) -> State.Id:
	var gravity_scale = 1.0 if character.intent.holds_jump else jump.release_gravity_scale

	character.move_horizontal(character.intent.direction, movement, delta)
	character.face(character.intent.direction)
	character.apply_gravity(delta, gravity_scale)

	return State.Id.FALL if character.velocity.y >= 0 else State.Id.NONE
