extends Control

@onready var next_scene = preload("res://scenes/main.tscn")

func _on_video_finished() -> void:
	get_tree().change_scene_to_packed(next_scene)
