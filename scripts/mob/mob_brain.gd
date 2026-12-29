class_name MobBrain
extends Intent

@export var navigation: NavigationAgent2D
@export var detection_range: float = 400.0
@export var attack_range: float = 30.0
@export var attack_cooldown_frames: int = 60

@onready var mob: Character = owner as Character

var _target: Node2D = null
var _last_attack_frame: int = FrameConstants.NEVER

func update() -> void:
	direction = 0
	wants_attack = false

	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group("player")
		if _target == null:
			return

	var to_target := _target.global_position - mob.global_position
	if to_target.length() > detection_range:
		return

	if absf(to_target.x) <= attack_range:
		_try_attack(signf(to_target.x))
	else:
		direction = _path_direction()

func _try_attack(side: float) -> void:
	if side != 0 and side != mob.facing:
		direction = side
		return

	var ready_frame := _last_attack_frame + attack_cooldown_frames
	if Engine.get_physics_frames() >= ready_frame:
		wants_attack = true
		_last_attack_frame = Engine.get_physics_frames()

func _path_direction() -> float:
	navigation.target_position = _target.global_position
	if navigation.is_navigation_finished():
		return 0
	var next := navigation.get_next_path_position()
	return signf(next.x - mob.global_position.x)
