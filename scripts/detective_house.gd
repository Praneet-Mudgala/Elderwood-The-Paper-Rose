extends Node2D

@onready var telephone = $Interactable/Telephone
@onready var door = $Interactable/Door

func _ready():
	telephone.call_completed.connect(door.unlock_door)
