extends ProgressBar

@onready var player: CharacterBody2D

func _ready() -> void:
	# Encontra o player usando o grupo (mais robusto que caminho absoluto)
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		print("No player found for health bar target!")
		return
	player = players[0]
	
	# Configura a barra
	max_value = 100
	value = player.health
	
	# Conecta ao sinal de mudança de vida
	player.health_changed.connect(_on_health_changed)

func _on_health_changed() -> void:
	value = player.health
