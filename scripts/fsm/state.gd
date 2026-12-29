@abstract class_name State extends Node

@abstract func id() -> State.Id
@abstract func physics_update(delta: float) -> State.Id

@onready var character: Character = owner as Character

enum Id {IDLE, RUN, JUMP, FALL, ATTACK, HURT, DEAD, NONE}

func enter(_from: State.Id) -> void:
	pass

func exit() -> void:
	pass
