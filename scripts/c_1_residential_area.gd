extends Node2D

signal transition_requested(destination: PackedScene, spawn_point: String)


func _ready():
	for entrance in $Entrances.get_children():
		if not entrance is Area2D:
			continue
		
		entrance.transition_requested.connect(_on_entrance_transition_requested)



func _on_entrance_transition_requested(destination: PackedScene, spawn_point: String):
	transition_requested.emit(destination, spawn_point)
