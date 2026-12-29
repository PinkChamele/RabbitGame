class_name Hitbox
extends Area2D

func get_hurtboxes() -> Array[Hurtbox]:
	var result: Array[Hurtbox] = []
	for area in get_overlapping_areas():
		if area is Hurtbox:
			result.append(area)
	return result
