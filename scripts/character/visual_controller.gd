extends Node2D

@export var run_speed: float = 130.0
@export var art_faces_left: bool = false

const ANIMATION_BY_STATE: Dictionary[State.Id, StringName] = {
	State.Id.IDLE: &"locomotion",
	State.Id.RUN: &"locomotion",
	State.Id.JUMP: &"jump",
	State.Id.FALL: &"fall",
	State.Id.ATTACK: &"attack",
	State.Id.HURT: &"hurt",
	State.Id.DEAD: &"death",
}

@onready var character: Character = owner as Character
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = anim_tree.get("parameters/playback")

func _ready() -> void:
	var fsm: FSM = character.get_node("FSM")
	fsm.state_changed.connect(_on_state_changed)

func _process(_delta: float) -> void:
	scale.x = character.facing * (-1 if art_faces_left else 1)
	anim_tree.set("parameters/locomotion/blend_position", absf(character.velocity.x) / run_speed)

func _on_state_changed(_from: State.Id, to: State.Id) -> void:
	if not ANIMATION_BY_STATE.has(to):
		return
	var anim_name := ANIMATION_BY_STATE[to]
	var tree_root := anim_tree.tree_root as AnimationNodeStateMachine
	if tree_root.has_node(anim_name):
		playback.travel(anim_name)
