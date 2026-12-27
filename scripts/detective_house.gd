extends Node2D

signal transition_requested(destination: PackedScene, spawn_point: String)
signal objective_changed(new_objective: String)

@onready var telephone = $Interactable/Telephone
@onready var door = $Interactable/Door

func _ready():
	telephone.call_completed.connect(_on_telephone_call_completed)
	door.transition_requested.connect(_on_transition_requested)


func _on_transition_requested(destination: PackedScene, spawn_point: String):
	transition_requested.emit(destination, spawn_point)


func _on_telephone_call_completed():
	objective_changed.emit("Travel to Elderwood.")
	door.unlock_door()
