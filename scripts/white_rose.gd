extends Area2D

signal chapter_one_ended

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")
@onready var player = get_node("/root/Main/Player")

var has_been_examined = false


func _ready():
	add_to_group("interactables")


func interact():
	if has_been_examined:
		return
	
	has_been_examined = true
	
	if player:
		player.set_movement_enabled(false)
	
	dialogue_box.start_dialogue([
		{
			"speaker": "Detective",
			"text": "It's a paper rose...?",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "It's just like those cases I came to investigate.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "Damn it... Don't tell me my friend was...",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "I... have to figure out what happened.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "But my head is starting to hurt...",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "Huh? I see someone over at the doorway...?",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Detective",
			"text": "HEY! WHO ARE YOU?",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
	])
	
	await dialogue_box.dialogue_finished
	
	chapter_one_ended.emit()
