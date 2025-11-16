extends Area2D
@onready var anim: AnimatedSprite2D = $anim

var coins := 1

# Use _on_body_entered para CharacterBody2D, RigidBody2D, etc.
func _on_body_entered(body: Node2D) -> void:
	Global.coins += coins
	print(Global.coins) 
	coletado()
	
func coletado():
	queue_free()
