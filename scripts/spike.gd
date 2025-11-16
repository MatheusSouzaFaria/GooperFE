# spike.gd
extends Area2D

@export var damage : int = 15

func _on_body_entered(body: Node2D):
	if body.has_method("take_damage"):
		body.take_damage(damage)
