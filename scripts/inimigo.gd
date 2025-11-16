extends CharacterBody2D


const SPEED = 100.0 # Esta é a velocidade em pixels por segundo
const PLAYER_ATTACK_DAMAGE = 100 # Dano alto para matar em um hit (100)
const ENEMY_MAX_HEALTH = 100 
const DAMAGE_COOLDOWN = 3.0 # NOVO TEMPO: 3 segundos de espera para aplicar o dano

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var ray: RayCast2D = $Ray
@onready var sprite: Sprite2D = $Sprite2D 
@onready var damage_timer: Timer = $DamageTimer # Novo nó Timer

var is_dead: bool = false
var player_in_range: CharacterBody2D = null # Variável para guardar o player quando ele encosta
@export var health: int = ENEMY_MAX_HEALTH

@export var direction := -1 # Inicie com um valor pequeno, ex: -1 (para a esquerda)

func _ready():
	# O timer agora usa a constante de 3.0 segundos
	damage_timer.wait_time = DAMAGE_COOLDOWN
	damage_timer.one_shot = true
	# Conexão automática feita por Godot, mas garanta que o sinal 'timeout' esteja conectado!
	damage_timer.timeout.connect(_on_damage_timer_timeout)


func _physics_process(delta: float) -> void:
	if is_dead: return
	
	# Adiciona gravidade. Note que a gravidade JÁ usa delta
	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	# Lógica de virar ao colidir com o RayCast (mantida)
	if ray.is_colliding():
		direction *= -1
		ray.scale.x *= -1
		flip()
		
	if direction:
		velocity.x = direction * SPEED 
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
func flip():
	# Inverte o sprite baseado na direção (mantido)
	sprite.flip_h = velocity.x > 0

			
@export var damage : int = 15

# FUNÇÃO REVISADA: Agora inicia o Timer, não aplica dano imediato
func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_dead: return
	
	if body.has_method("take_damage"):
		# 1. Armazena a referência do Player
		player_in_range = body
		
		# 2. Se o Timer não estiver rodando, inicia a contagem de 3 segundos
		if not damage_timer.is_stopped(): return
		
		damage_timer.start()
		print("Player entrou no alcance. Dano será aplicado em ", DAMAGE_COOLDOWN, "s.")
		
# Novo método para aplicar o dano quando o Timer zera
func _on_damage_timer_timeout() -> void:
	# Verifica se o player ainda está no alcance (se 'player_in_range' tem um valor)
	if is_instance_valid(player_in_range):
		player_in_range.take_damage(damage)
		print("DANO APLICADO após 3 segundos.")
		# Reinicia o Timer para aplicar dano contínuo enquanto o player estiver encostando
		damage_timer.start()


# Novo método para resetar o Timer quando o Player sai da área
func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		damage_timer.stop()
		player_in_range = null
		print("Player saiu. Timer resetado.")


## ⚔️ FUNÇÕES DE COMBATE (Mantidas)
func apply_attack_damage():
	# Este é o ataque do player no inimigo. Se o inimigo morrer, o Timer é interrompido em 'die()'
	take_damage(PLAYER_ATTACK_DAMAGE)

func take_damage(amount: int):
	if is_dead: return
	
	health = clamp(health - amount, 0, ENEMY_MAX_HEALTH)
	
	if health <= 0:
		die()

func die():
	if is_dead: return
	
	is_dead = true
	# CRUCIAL: Interrompe o Timer para não dar dano ao Player depois de morto
	damage_timer.stop() 
	
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	var collision_shape = find_child("CollisionShape2D") 
	if collision_shape and collision_shape is CollisionShape2D:
		collision_shape.disabled = true
	
	if animation_player.has_animation("die"):
		animation_player.play("die") 
		await animation_player.animation_finished
	
	queue_free()
