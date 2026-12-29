extends State

@export var movement: MovementProfile
@export var stun_frames: int = 24
@export var knockback: Vector2 = Vector2(120, -120)

var _enter_frame: int = FrameConstants.NEVER

func id() -> State.Id:
	return State.Id.HURT

func enter(_from: State.Id) -> void:
	_enter_frame = Engine.get_physics_frames()
	character.velocity = Vector2(knockback.x * character.hit_direction, knockback.y)
	character.hurtbox.set_vulnerable(false)

func physics_update(delta: float) -> State.Id:
	var elapsed = Engine.get_physics_frames() - _enter_frame
	character.move_horizontal(0, movement, delta)
	character.apply_gravity(delta)

	if elapsed < stun_frames:
		return State.Id.NONE
	if not character.is_on_floor():
		return State.Id.FALL
	if character.intent.direction != 0:
		return State.Id.RUN
	return State.Id.IDLE

func exit() -> void:
	character.hurtbox.set_vulnerable(true)
