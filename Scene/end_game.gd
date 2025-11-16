# game_over.gd (Sem alterações necessárias)
extends Control

# Este é o caminho da cena que o botão Restart irá carregar

func _on_quitgamebtn_pressed() -> void:
	get_tree().quit()


func _on_creditsbtn_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/créditos.tscn")
