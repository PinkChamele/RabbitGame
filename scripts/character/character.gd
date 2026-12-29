@abstract class_name Character
extends CharacterBody2D

@onready var health: Health = $Health
@onready var fsm: FSM = $FSM
@onready var intent: Intent = $Intent
@onready var hitbox_pivot: Node2D = $HitBoxPivot
@onready var hitbox: Hitbox = $HitBoxPivot/Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox

var facing: int = 1
var hit_direction: int = 1

func _ready() -> void:
	health.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_hit_received)
	fsm.init()

func _on_died() -> void:
	fsm.force(State.Id.DEAD)

func _on_hit_received(_damage: float, source: Node2D) -> void:
	if health.is_dead():
		return
	hit_direction = 1 if global_position.x >= source.global_position.x else -1
	fsm.force(State.Id.HURT)

func move_horizontal(direction: float, profile: MovementProfile, delta: float) -> void:
	velocity.x = move_toward(velocity.x, profile.speed * direction, profile.acceleration * delta)

func apply_gravity(delta: float, multiplier: float = 1.0) -> void:
	velocity += get_gravity() * delta * multiplier

func face(direction: float) -> void:
	if direction > 0:
		facing = 1
	elif direction < 0:
		facing = -1
	hitbox_pivot.scale.x = facing

func _physics_process(delta: float) -> void:
	intent.update()
	fsm.physics_update(delta)
	move_and_slide()
