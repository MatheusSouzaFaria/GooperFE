extends Control

func _on_close_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://prefabs/title_screen.tscn")
