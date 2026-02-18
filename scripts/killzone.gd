extends Area2D

@onready var timer: Timer = $Timer

var body_to_kill: Node2D = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	body_to_kill = body
	timer.start()

func _on_timer_timeout() -> void:
	if body_to_kill == null:
		return
	
	if body_to_kill.has_method("handle_death"):
		body_to_kill.handle_death()
