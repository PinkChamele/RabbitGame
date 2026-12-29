extends Area2D

@onready var timer: Timer = $Timer

var _to_kill: Array[Health] = []

func _on_body_entered(body: Node2D) -> void:
	var health := Health.of(body)
	if health == null or health in _to_kill:
		return

	_to_kill.append(health)
	if timer.is_stopped():
		timer.start()

func _on_timer_timeout() -> void:
	for health in _to_kill:
		if is_instance_valid(health):
			health.kill()
	_to_kill.clear()
