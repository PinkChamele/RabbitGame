extends State

@export var movement: MovementProfile
@export var despawn_frames: int = 0

var _enter_frame: int = FrameConstants.NEVER

func id() -> State.Id:
	return State.Id.DEAD

func enter(_from: State.Id) -> void:
	_enter_frame = Engine.get_physics_frames()
	character.hurtbox.set_vulnerable(false)

func physics_update(delta: float) -> State.Id:
	var elapsed = Engine.get_physics_frames() - _enter_frame
	character.move_horizontal(0, movement, delta)
	character.apply_gravity(delta)

	if despawn_frames > 0 and elapsed >= despawn_frames:
		character.queue_free()
	return State.Id.NONE
