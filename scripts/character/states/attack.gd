extends State

@export var movement: MovementProfile
@export var attack: AttackData

var _enter_frame: int = FrameConstants.NEVER
var _already_hit: Array[Hurtbox] = []

func id() -> State.Id:
	return State.Id.ATTACK

func enter(_from: State.Id) -> void:
	_enter_frame = Engine.get_physics_frames()
	_already_hit.clear()

func physics_update(delta: float) -> State.Id:
	var elapsed = Engine.get_physics_frames() - _enter_frame
	character.move_horizontal(0, movement, delta)

	if attack.is_active(elapsed):
		_hit_new_targets()

	if not character.is_on_floor():
		return State.Id.FALL
	if not attack.is_finished(elapsed):
		return State.Id.NONE
	if character.intent.direction != 0:
		return State.Id.RUN
	return State.Id.IDLE

func exit() -> void:
	_already_hit.clear()

func _hit_new_targets() -> void:
	for hurtbox in character.hitbox.get_hurtboxes():
		if hurtbox in _already_hit:
			continue
		_already_hit.append(hurtbox)
		hurtbox.receive_hit(attack.damage, character)
