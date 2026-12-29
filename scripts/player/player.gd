class_name Player
extends Character

func _on_died() -> void:
	super()
	get_tree().reload_current_scene.call_deferred()
