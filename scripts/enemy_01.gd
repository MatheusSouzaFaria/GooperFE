extends CharacterBody2D

const ENEMY_DAMAGE_AMOUNT = 10 # Dano causado pelo INIMIGO ao Player
const PLAYER_ATTACK_DAMAGE = 10 # Dano causado pelo ATAQUE do Player ao Inimigo
@export var health: int = 30 # Vida do inimigo

var dir = 1
var player_in_range = false 
var is_attacking = false
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_detector: Area2D = $Area2D 

# Variável para a cena da moeda (VERIFIQUE SE ESTE CAMINHO ESTÁ CORRETO!)
const COIN_SCENE = preload("res://entities/coin.tscn") 

func _ready():
	anim.animation_finished.connect(_on_animation_finished)

func _process(delta):
	
	if health <= 0: return # Para evitar que o inimigo tente se mover ou atacar se estiver morto
	
	if is_attacking:
		velocity.x = 0
		if anim.animation != "attack":
			anim.play("attack")
			var player = get_player_in_area()
			if is_instance_valid(player):
				anim.flip_h = (player.global_position.x < global_position.x)
	else:
		velocity.x = 50 * dir
		anim.play("walk")
		
		# Lógica de patrulha
		if dir == 1:
			anim.flip_h = false
			if $RayRight.is_colliding() or not $RayFloorRight.is_colliding():
				dir = -1
		else:
			anim.flip_h = true
			if $RayLeft.is_colliding() or not $RayFloorLeft.is_colliding():
				dir = 1
	
	move_and_slide()

# --- FUNÇÕES DE COMBATE ---

func get_player_in_area():
	var bodies = area_detector.get_overlapping_bodies()
	for body in bodies:
		if body.is_in_group("player"): 
			return body
	return null

# FUNÇÃO CRÍTICA: Chamada pelo ataque do Player (Hitbox/Attack_Area)
func apply_attack_damage():
	if health <= 0: return

	health -= PLAYER_ATTACK_DAMAGE
	
	print("Inimigo atacado! Vida restante: ", health) # Para debug

	if health <= 0:
		die()

func drop_coin():
	var coin = COIN_SCENE.instantiate()
	# Tenta adicionar a moeda ao nó principal para que ela não seja deletada
	var parent_node = get_tree().get_first_node_in_group("game_root") # Use o nó principal do seu jogo
	if parent_node:
		parent_node.add_child(coin) 
	else:
		get_tree().root.add_child(coin) # Fallback para o nó raiz
		
	coin.global_position = global_position 

func die():
	drop_coin() # Droppa a moeda
	
	# Desativa todas as colisões
	var main_collision = get_node_or_null("CollisionShape2D")
	if main_collision:
		main_collision.set_deferred("disabled", true) 
	
	set_physics_process(false)
	is_attacking = false
	area_detector.set_deferred("monitoring", false)
	
	if anim.has_animation("die"):
		anim.play("die") 
		await anim.animation_finished
	
	queue_free()

# FUNÇÕES DE DETECÇÃO DE ÁREA
func _on_area_2d_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true
		if not is_attacking:
			is_attacking = true
		pass

func _on_area_2d_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false

func _on_animation_finished():
	if anim.animation == "attack":
		if player_in_range:
			var player = get_player_in_area()
			if is_instance_valid(player):
				player.take_damage(ENEMY_DAMAGE_AMOUNT)
		
		is_attacking = false
