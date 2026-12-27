extends Node2D

signal transition_requested(destination: PackedScene, spawn_point: String)

@onready var telephone = $Interactable/Telephone
@onready var door = $Interactable/Door

func _ready():
	telephone.call_completed.connect(door.unlock_door)
	door.transition_requested.connect(_on_transition_requested)


func _on_transition_requested(destination: PackedScene, spawn_point: String):
	transition_requested.emit(destination, spawn_point)
