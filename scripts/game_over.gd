extends Control


func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")




func _on_go_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
