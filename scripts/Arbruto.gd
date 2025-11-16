extends CharacterBody2D

# Configurações do Inimigo
const SPEED = 100.0
var direction: int = -1 # -1 para esquerda, 1 para direita.
var health: int = 20

# Carrega a gravidade do projeto. Trocado para 'var' por causa do ProjectSettings.
var GRAVITY: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# Referências aos Nódulos
# ATENÇÃO: Os nomes agora correspondem exatamente aos nós na sua cena (painel esquerdo).

@onready var hurtbox: Area2D = $collision/HurtBox # Corrigido o caminho completo!
@onready var wall_detector: RayCast2D = $wall_detector1 # Corrigido para minúsculas
@onready var wall_detector2: RayCast2D = $wall_detector2 # Corrigido para minúsculas
@onready var sprite: AnimatedSprite2D = $sprite # Corrigido para minúsculas

func _physics_process(delta: float) -> void:
	# 1. Aplicar Gravidade
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	# 2. Movimento Lateral
	velocity.x = direction * SPEED
	
	# 3. Lógica de Patrulha (Inverter direção ao encontrar parede)
	# RayCast na direção atual do movimento
	if direction == -1 and wall_detector.is_colliding():
		direction = 1
	elif direction == 1 and wall_detector2.is_colliding():
		direction = -1
	
	# 4. Virar o Sprite e Animar
	sprite.flip_h = direction > 0 # Vira o sprite para a direita quando direction é 1
	sprite.play("walk") # Garante que a animação 'walk' está tocando.
	
	# 5. Mover e Deslizar
	move_and_slide()

# --- Lógica de Dano (conectada ao sinal body_entered da Hurtbox) ---
func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("playerDamage"):
		health -= 10
		print("Arbruto tomou dano. Vida restante: ", health)
		
		if health <= 0:
			queue_free()
