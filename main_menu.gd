extends Control

func _on_button_pressed() -> void:
	# This line deletes the menu and loads your game level!
	get_tree().call_deferred("change_scene_to_file","res://main.tscn")
