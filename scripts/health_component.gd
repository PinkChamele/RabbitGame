extends Node
class_name HealthComponent

signal died
signal health_changed(current_health)

@export var max_health: float = 100.0
@onready var current_health: float = max_health

func take_damage(amount: float):
	current_health -= amount
	health_changed.emit(current_health)
	
	if current_health <= 0:
		died.emit()

func is_dead() -> bool:
	return current_health <= 0
