# Nome do arquivo: enemy.gd (ou Mob.gd)
extends CharacterBody2D

# --- Constantes de Configuração ---

const SPEED = 300.0        # Velocidade máxima em pixels/segundo
const JUMP_VELOCITY = -400.0 # Se o inimigo puder pular
const ACCELERATION = 20.0    # Controla a rapidez com que atinge a velocidade máxima (sensação de peso)

# --- Variáveis de Estado ---

# Direção do movimento: 1.0 (direita) ou -1.0 (esquerda)
var move_direction := -1.0 

# A gravidade é puxada das configurações do projeto
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

# --- Referências de Nodos (@onready) ---

# CORRIGIDO: Usa o nome EXATO do nó na cena: "wall_detector"
@onready var wall_check: RayCast2D = $wall_detector 

# CORRIGIDO: Usa o nome EXATO do nó na cena: "texture"
@onready var sprite: Sprite2D = $texture 

# --- Função Principal de Física ---

func _physics_process(delta: float) -> void:
	
	# 1. Aplicar Gravidade
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# 2. Lógica de Colisão/Mudança de Direção (Inimigo Anda-e-Volta)
	# Verifica se está no chão E se o detector de parede está colidindo.
	if is_on_floor() and wall_check.is_colliding():
		# Inverte a direção
		move_direction *= -1.0 
		
		# Ajusta o ponto final do RayCast para que ele aponte para a nova direção.
		# Isto é crucial para que ele detecte a próxima parede corretamente.
		# Se a target_position X for 20, ela vira -20.
		wall_check.target_position.x *= -1
		
	# 3. Movimento Horizontal com Aceleração (o principal ajuste de física)
	
	# Define a velocidade alvo (o valor final que queremos atingir)
	var target_velocity_x = move_direction * SPEED
	
	# Interpola (suaviza) a velocidade atual para a velocidade alvo.
	# Isso SIMULA aceleração/desaceleração e corrige o erro do `* delta` na velocidade.
	velocity.x = lerp(velocity.x, target_velocity_x, ACCELERATION * delta)

	# 4. Orientação do Sprite
	# Flipa o sprite com base na direção de movimento (se for negativa, flipa).
	if move_direction != 0:
		sprite.flip_h = move_direction < 0

	# 5. Mover e Deslizar (Aplica a velocidade calculada e resolve colisões)
	move_and_slide()
