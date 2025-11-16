# TitleScreen.gd (PARA UM NÓ DE MENU/TELA INICIAL)
extends Control

func _on_start_btn_pressed() -> void:
	# Este comando muda a cena quando o botão "Start" é pressionado
	get_tree().change_scene_to_file("res://Scene/game.tscn") 

func _on_quit_btn_pressed() -> void:
	# Este comando fecha o jogo
	get_tree().quit()


func _on_credits_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://Scene/créditos.tscn")
