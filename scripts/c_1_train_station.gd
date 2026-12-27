extends Node2D

signal transition_requested(destination: PackedScene, spawn_point: String)
signal objective_changed(new_objective: String)


func _ready():
	for entrance in $Entrances.get_children():
		if not entrance is Area2D:
			continue
		
		entrance.transition_requested.connect(_on_entrance_transition_requested)
	
	await get_tree().create_timer(0.3).timeout
	
	update_objective()


func _on_entrance_transition_requested(destination: PackedScene, spawn_point: String):
	transition_requested.emit(destination, spawn_point)


func update_objective():
	objective_changed.emit("Go to your friend's house.")
