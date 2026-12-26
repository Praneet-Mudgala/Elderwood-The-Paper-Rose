extends Area2D

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")

var call_completed = false

func _ready():
	add_to_group("interactables")


func interact():
	if not call_completed:
		dialogue_box.start_dialogue([
			{
				"speaker": "Detective",
				"text": "I should call my friend first.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			}
		])
		return
	
	print("used door") # placeholder


func unlock_door():
	call_completed = true
