@abstract class_name Intent
extends Node

var direction: float = 0
var wants_attack: bool = false
var holds_jump: bool = false

@abstract func update() -> void

func consume_recent_jump() -> bool:
	return false
