extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0

@onready var health: HealthComponent = $HealthComponent
@onready var attack: AttackComponent = $AttackComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	health.died.connect(handle_death)
	add_to_group("Player")

func is_attacking():
	return sprite.animation == "attack"

func execute_attack() -> void:
	if is_attacking():
		return

	sprite.play("attack")
	attack.execute()

func take_damage(amount: float):
	health.take_damage(amount)
	sprite.play("hit")

func handle_death():
	get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	var is_floored = is_on_floor()

	if not is_floored:
		velocity += get_gravity() * delta
	if health.is_dead():
		return

	if Input.is_action_just_pressed("jump") and is_floored:
		sprite.play("jump")
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		var faced_left = direction < 0

		velocity.x = direction * SPEED
		sprite.flip_h = faced_left
		attack.set_facing(faced_left)
		sprite.play("run")
	else:
		if sprite.animation == "run":
			sprite.play("idle")
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_pressed("attack"):
		execute_attack()

	move_and_slide()

func _on_animation_finished() -> void:
	sprite.play("idle")
