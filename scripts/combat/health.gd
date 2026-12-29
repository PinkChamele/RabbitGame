extends Node
class_name Health

signal died
signal health_changed(current_health)

@export var max_health: float = 100.0
@onready var current_health: float = max_health

func take_damage(amount: float):
	if is_dead():
		return

	current_health -= amount
	health_changed.emit(current_health)

	if current_health <= 0:
		died.emit()

func kill() -> void:
	take_damage(current_health)

static func of(node: Node) -> Health:
	for child in node.get_children():
		if child is Health:
			return child
	return null

func is_dead() -> bool:
	return current_health <= 0
