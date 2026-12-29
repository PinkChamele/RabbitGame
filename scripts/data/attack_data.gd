class_name AttackData
extends Resource

@export var startup_frames: int
@export var active_frames: int
@export var recovery_frames: int
@export var damage: float

var total_frames: int:
	get: return startup_frames + active_frames + recovery_frames

func is_active(elapsed: int) -> bool:
	return elapsed >= startup_frames and elapsed < startup_frames + active_frames

func is_finished(elapsed: int) -> bool:
	return elapsed >= total_frames
