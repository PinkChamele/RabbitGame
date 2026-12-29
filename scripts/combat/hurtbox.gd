class_name Hurtbox
extends Area2D

signal hit_received(damage: float, source: Node2D)

@export var health: Health

func receive_hit(damage: float, source: Node2D) -> void:
	health.take_damage(damage)
	hit_received.emit(damage, source)

func set_vulnerable(value: bool) -> void:
	set_deferred("monitorable", value)
