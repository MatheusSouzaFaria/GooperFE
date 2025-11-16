extends CharacterBody2D

# --- CONFIGURAÇÃO DE CENAS ---
const SCENE_GAME_OVER = "res://Scene/game_over.tscn"
const PLAYER_DAMAGE = 10 # Dano que o player recebe do inimigo (Ajustado no código do inimigo)

# --- CONSTANTES DE MOVIMENTO ---
const SPEED = 200.0
const ACCEL_RATE = 15.0
const FRICTION_RATE = 20.0
const JUMP_VELOCITY = -350.0
const DASH_FORCE = 900.0
const DASH_DURATION = 0.12

# --- GAME FEEL TIMERS ---
const COYOTE_TIME = 0.1
const JUMP_BUFFER_TIME = 0.1

# --- ESTADOS E SINAIS ---
signal health_changed()

@export var health: int = 100:
	set(value):
		health = clamp(value, 0, 100)
		health_changed.emit()
		if health <= 0:
			die()

var is_attacking: bool = false
var is_dead: bool = false
var is_dashing: bool = false
var can_dash: bool = true
var dash_direction: Vector2 = Vector2.RIGHT
var gravity: float
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var contador_de_moeda: int = 0


# --- NÓS ONREADY ---
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var dash_timer: Timer = $DashTimer
@onready var attack_area: Area2D = $Hitbox # Area2D do ataque
@onready var hitbox_left: CollisionShape2D = $Hitbox/Collision1
@onready var hitbox_right: CollisionShape2D = $Hitbox/Collision2


func _ready():
	add_to_group("player")
	$Camera2D.make_current()
	gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
	dash_timer.wait_time = DASH_DURATION
	dash_timer.one_shot = true	
	
	# Desabilita as colisões de ataque no início
	hitbox_left.disabled = true
	hitbox_right.disabled = true
	
	# Define a direção inicial do dash
	dash_direction = Vector2.LEFT if anim.flip_h else Vector2.RIGHT
	
	
	# CONEXÃO DO SINAL: ESSENCIAL PARA O DANO!
	attack_area.body_entered.connect(_on_attack_area_body_entered)


func _process(delta: float) -> void:
	coyote_timer = max(0.0, coyote_timer - delta)
	jump_buffer_timer = max(0.0, jump_buffer_timer - delta)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

func _physics_process(delta: float) -> void:
	if is_dead: return
	
	# Reseta o dash e o coyote time
	if is_on_floor():
		can_dash = true
		coyote_timer = COYOTE_TIME
		
	if is_dashing:
		velocity = dash_direction * DASH_FORCE
		move_and_slide()
		animations(0)
		return
		
	if not is_on_floor(): velocity.y += gravity * delta
	
	var direction = Input.get_axis("left", "right")
	
	if not is_attacking:
		# --- MOVIMENTO ---
		if direction:
			var target_speed = direction * SPEED
			velocity.x = lerp(velocity.x, target_speed, ACCEL_RATE * delta)
			# Mantido: Altera flip_h com base na direção do movimento
			anim.flip_h = direction > 0
		else:
			velocity.x = move_toward(velocity.x, 0, FRICTION_RATE * SPEED * delta)
		
		# --- SALTO ---
		var can_coyote_jump = coyote_timer > 0.0
		var has_jump_buffered = jump_buffer_timer > 0.0
		if has_jump_buffered and (is_on_floor() or can_coyote_jump):
			velocity.y = JUMP_VELOCITY
			jump_buffer_timer = 0.0
			coyote_timer = 0.0
			
		# --- INPUT DE AÇÃO ---
		# Assume que "attack" é o botão do mouse ou uma tecla configurada
		if Input.is_action_just_pressed("attack"):
			is_attacking = true
			attack()
		if Input.is_action_just_pressed("dash") and can_dash:
			start_dash(direction)
	
	if is_attacking:
		# Paralisa ou reduz o movimento durante o ataque
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	animations(direction)
	move_and_slide()

# --- FUNÇÕES DE COMBATE E MOVIMENTO ---

func start_dash(current_input_direction: float) -> void:
	if current_input_direction != 0:
		dash_direction = Vector2(current_input_direction, 0).normalized()
	else:
		# Se não houver input, usa a direção atual do sprite
		dash_direction = Vector2(-1, 0) if anim.flip_h else Vector2(1, 0)
		
	is_dashing = true
	can_dash = false
	if dash_direction.x != 0:
		# Mantido: Atualiza o flip_h para refletir a direção do dash
		anim.flip_h = dash_direction.x > 0
		
	anim.play("dash")
	dash_timer.start()

func _on_dash_timer_timeout() -> void:
	is_dashing = false
	velocity.x = 0

func attack() -> void:
	# 1. HABILITA AMBAS AS COLISÕES PARA ATAQUE TOTAL (SOLICITADO)
	hitbox_left.disabled = false
	hitbox_right.disabled = false
		
	# 2. INICIA A ANIMAÇÃO DE ATAQUE
	anim.play("attackt")
	
# FUNÇÃO CHAMADA PELO SINAL body_entered DO NÓ $Hitbox (Attack_Area)
func _on_attack_area_body_entered(body):
	# O dano só é aplicado se:
	# 1. O player estiver no estado de ataque (is_attacking == true)
	# 2. O corpo (inimigo) tiver a função para receber o dano de ataque do player
	
	# Não há mais verificação de direção. Se o player estiver atacando, o hit é aplicado.
	if is_attacking and body.has_method("apply_attack_damage"):
		body.apply_attack_damage()
		
		# 3. CRUCIAL: Desabilitar as colisões IMEDIATAMENTE após aplicar o dano
		# Isso impede que a colisão de dano persista e cause múltiplos hits em um frame
		hitbox_left.set_deferred("disabled", true)
		hitbox_right.set_deferred("disabled", true)


func take_damage(amount: int):
	if not is_dead: health -= amount

func die():
	if is_dead: return
	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	# Garante que o game over é chamado
	get_tree().change_scene_to_file(SCENE_GAME_OVER)

func _on_animated_sprite_2d_animation_finished() -> void:
	if anim.animation == "attackt":
		# 1. DESATIVA O ESTADO DE ATAQUE
		is_attacking = false
		# 2. GARANTE que as colisões de ataque estejam desabilitadas (redundância de segurança)
		hitbox_left.set_deferred("disabled", true)
		hitbox_right.set_deferred("disabled", true)
		
	animations(Input.get_axis("left", "right"))

func animations(direction) -> void:
	if is_dashing: anim.play("dash")
	elif is_attacking: anim.play("attackt")
	elif is_on_floor():
		if direction != 0: anim.play("walk")
		else: anim.play("idle")
	else: anim.play("jump")
