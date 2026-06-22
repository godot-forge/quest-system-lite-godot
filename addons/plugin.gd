@tool
extends EditorPlugin

func _enter_tree() -> void:
	add_autoload_singleton("QuestSystem", "res://addons/quest_system_lite/quest_system.gd")

func _exit_tree() -> void:
	remove_autoload_singleton("QuestSystem")
