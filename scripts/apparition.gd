extends Area2D

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")

var has_been_questioned = false


func _ready():
	add_to_group("interactables")


func interact():
	if has_been_questioned:
		dialogue_box.start_dialogue([
			{
				"speaker": "Detective",
				"text": "It's like a ghost... What is this?",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			}
		])
		
		await dialogue_box.dialogue_finished
		
		return
	
	has_been_questioned = true
	
	dialogue_box.start_dialogue([
	{
		"speaker": "Detective",
		"text": "HEY! Who are you?!",
		"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
	},
	{
		"speaker": "Detective",
		"text": "What? My arm is passing through you...?",
		"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
	},
	{
		"speaker": "Detective",
		"text": "Is this even real?",
		"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
	}
	])
	
	await dialogue_box.dialogue_finished
	
	return
