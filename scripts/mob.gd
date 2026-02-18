extends CharacterBody2D

@export var movement_speed: float = 100.0
@export var detection_range: float = 400.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var navigation: NavigationAgent2D = $NavigationAgent2D
@onready var attack: AttackComponent = $AttackComponent
@onready var attack_cooldown: Timer = $AttackCooldown

var can_attack = true
var is_attacking = false
var player: Node2D = null

func _ready():
	player = get_tree().get_first_node_in_group("Player")

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	if player == null:
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player < detection_range:
		chase_and_attack()
	else:
		velocity.x = move_toward(velocity.x, 0, movement_speed)

	move_and_slide()

func chase_and_attack():
	if is_attacking or health.is_dead():
		return

	navigation.target_position = player.global_position

	if not navigation.is_target_reachable():
		return
	if navigation.is_target_reached():
		if can_attack:
			execute_attack()
		velocity.x = 0
		return

	var next_path_pos = navigation.get_next_path_position()
	var dir = global_position.direction_to(next_path_pos)

	velocity.x = dir.x * movement_speed
	
	if dir.x != 0:
		sprite.play("run")
		sprite.flip_h = dir.x > 0
		attack.set_facing(dir.x < 0)

func execute_attack():
	if not can_attack:
		return

	cooldown_attack()
	is_attacking = true
	var attack_landed = attack.execute()

	sprite.play("attack")

func cooldown_attack():
	can_attack = false
	attack_cooldown.start()

func take_damage(damage: float) -> void:
	if health.is_dead():
		return

	cooldown_attack()
	sprite.play("hit")
	health.take_damage(damage)

func handle_death():
	sprite.play("die")

func _on_animation_finished() -> void:
	if sprite.animation == "die":
		queue_free()
	elif sprite.animation == "attack":
		is_attacking = false
	sprite.play("idle")

func _on_died() -> void:
	handle_death()

func _on_attack_cooldown_timeout():
	can_attack = true
	is_attacking = false
