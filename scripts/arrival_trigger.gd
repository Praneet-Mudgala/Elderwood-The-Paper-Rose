extends Area2D

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")

var has_triggered = false


func _ready():
	set_deferred("monitoring", true)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return
	
	if has_triggered:
		return
	
	has_triggered = true
	set_deferred("monitoring", false)
	body.set_movement_enabled(false)
	
	dialogue_box.start_dialogue([
			{
				"speaker": "Detective",
				"text": "Hey! I'm here!",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			},
			{
				"speaker": "Detective",
				"text": "...Hello? ...He must be asleep.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			},
			{
				"speaker": "Detective",
				"text": "But what happened here? It's like there was a struggle.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			},
			{
				"speaker": "Detective",
				"text": "And there are muddy footprints all over the floor.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			},
			{
				"speaker": "Detective",
				"text": "They lead further into the house. I should take a look.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			}
	])
	
	await dialogue_box.dialogue_finished
	
	body.set_movement_enabled(true)
