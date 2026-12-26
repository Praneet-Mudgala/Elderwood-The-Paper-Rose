extends Node2D

@onready var dialogue_box = $UI/DialogueBox


func _ready() -> void:
	# test
	
	dialogue_box.start_dialogue([
		{
			"speaker": "Detective",
			"text": "It's time to solve this mystery",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "I need to go back home...",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		}
	])
