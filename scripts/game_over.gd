# game_over.gd (Sem alterações necessárias)
extends Control

# Este é o caminho da cena que o botão Restart irá carregar
func _on_restartbtn_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/game.tscn")

func _on_quitgamebtn_pressed() -> void:
	get_tree().quit()
