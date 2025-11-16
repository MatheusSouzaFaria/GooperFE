extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -20.0

var direction := -1
var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")

var health = 20

@onready var hurtbox: Area2D = $Hurtbox
@onready var wall_detector: RayCast2D = $wall_detector
@onready var wall_detector2: RayCast2D = $wall_detector2
@onready var sprite: Sprite2D = $texture   # seu sprite principal

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# movimento lateral
	velocity.x = direction * SPEED
	move_and_slide()
	
	# se o raycast da frente tocar em algo, inverte direção
	if wall_detector.is_colliding() and direction == -1:
		direction = 1
	elif wall_detector2.is_colliding() and direction == 1:
		direction = -1
	
	# vira o sprite de acordo com a direção
	sprite.flip_h = direction > 0

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("playerDamage"):
		health -= 10
		print("tomou dano")
		if health <= 0:
			queue_free()
