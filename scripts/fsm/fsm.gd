extends Node
class_name FSM

signal state_changed(from: State.Id, to: State.Id)

var _states_map: Dictionary[State.Id, State] = {}
var _current_id: State.Id = State.Id.NONE

func _ready() -> void:
	for child in get_children():
		if child is State:
			_states_map[child.id()] = child

func init() -> void:
	_current_id = State.Id.IDLE
	_states_map[_current_id].enter(State.Id.NONE)
	state_changed.emit(State.Id.NONE, _current_id)

func physics_update(delta: float) -> void:
	var next_id: State.Id = _states_map[_current_id].physics_update(delta)

	if next_id != State.Id.NONE and next_id != _current_id:
		_switch_to(next_id)

func force(next_id: State.Id) -> void:
	if _current_id == State.Id.DEAD:
		return
	_switch_to(next_id)

func _switch_to(next_id: State.Id) -> void:
	assert(_states_map.has(next_id), "No such state exists: %s" % next_id)
	var prev_id = _current_id
	var names = State.Id.keys()

	_states_map[prev_id].exit()
	_current_id = next_id
	_states_map[next_id].enter(prev_id)

	print("%s -> %s" % [names[prev_id], names[next_id]])
	state_changed.emit(prev_id, next_id)
