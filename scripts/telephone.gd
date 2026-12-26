extends Area2D

signal call_completed

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")

var has_been_used = false

func _ready():
	add_to_group("interactables")


func interact():
	if has_been_used:
		dialogue_box.start_dialogue([
		{
			"speaker": "Detective",
			"text": "I need to get going.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		}
		])
		return
	
	has_been_used = true
	
	dialogue_box.start_dialogue([
		{
			"speaker": "Friend",
			"text": "Hello?",
			#"portrait":
		},
		{
			"speaker": "Detective",
			"text": "Hey, it's me.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Friend",
			"text": "Oh, hey! It's been a while. Do you need anything?",
			#"portrait":
		},
		{
			"speaker": "Detective",
			"text": "Yeah, I'm coming in town for a bit and need a place to stay.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Friend",
			"text": "Huh? Why, are you investigating something?",
			#"portrait":
		},
		{
			"speaker": "Detective",
			"text": "Yeah, that old paper rose murder cases. I've got a lead on them.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Friend",
			"text": "Oh, those? ... Well, feel free to stay at my place.",
			#"portrait":
		},
		{
			"speaker": "Detective",
			"text": "Thanks, I'll see you soon.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Friend",
			"text": "Alright, see you.",
			#"portrait":
		},
		{
			"speaker": "Detective",
			"text": "I should get going now.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		}
	])
	
	await dialogue_box.dialogue_finished
	
	call_completed.emit()
