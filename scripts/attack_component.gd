extends Node2D
class_name AttackComponent

@export var damage: float = 20.0
@export var distance: float = 20.0
@onready var hitbox: RayCast2D = $RayCast2D
@export_flags_2d_physics var target_mask: int = 1

func _ready() -> void:
	hitbox.collision_mask = target_mask
	hitbox.enabled = true
	hitbox.target_position.x = distance

func execute() -> bool:
	hitbox.force_raycast_update()
	
	print("is colliding:" + str(hitbox.is_colliding()))

	if hitbox.is_colliding():
		var target = hitbox.get_collider()
		print("has method: " + str(target.has_method("take_damage")))
		if target.has_method("take_damage"):
			target.take_damage(damage)
			return true
	return false

func set_facing(is_left: bool):
	scale.x = -1 if is_left else 1
