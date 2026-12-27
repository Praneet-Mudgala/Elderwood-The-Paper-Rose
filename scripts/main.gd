extends Node2D

@onready var player = $Player
@onready var dialogue_box = $UI/DialogueBox

func _ready() -> void:
	dialogue_box.dialogue_started.connect(_on_dialogue_started)
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	
	var starting_district = $WorldContainer.get_child(0)
	starting_district.transition_requested.connect(_on_transition_requested)
	
	# opening
	$UI/BlackScreen.show()
	await dialogue_box.start_dialogue([
		{
			"speaker": "???",
			"text": "For years I've tried to forget about this case.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "???",
			"text": "There's been a string of unsolved murders in one town.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "???",
			"text": "No one could ever solve it since there were somehow no details left behind each time.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "???",
			"text": "They only knew it was the same culprit because the culprit would leave an origami rose on each crime scene before leaving.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "???",
			"text": "Everyone else has given up, but I think I have a good lead.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "???",
			"text": "I need to return to Elderwood.",
			#"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		}
	])
	
	await dialogue_box.dialogue_finished
	
	dialogue_box.start_dialogue([
		{
			"speaker": "Detective",
			"text": "I should call my friend who lives there. I'll need a place to stay.",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		
	])


func _on_transition_requested(destination: PackedScene, spawn_point: String):
	await change_district(destination, spawn_point)


func change_district(destination: PackedScene, spawn_point: String):
	var black = $UI/BlackScreen
	
	black.show()
	black.color = Color(0, 0, 0, 0)
	
	var tween = create_tween()
	tween.tween_property(black, "color:a", 1.0, 0.5)
	
	for child in $WorldContainer.get_children():
		child.queue_free()
	
	await get_tree().process_frame
	
	var new_district = destination.instantiate()
	$WorldContainer.add_child(new_district)
	
	new_district.transition_requested.connect(_on_transition_requested)
	
	var spawn = new_district.get_node("SpawnPoints/" + spawn_point) as Marker2D
	$Player.global_position = spawn.global_position
	
	tween = create_tween()
	tween.tween_property(black, "color:a", 0.0, 0.5)
	await tween.finished
	
	black.hide()


func fade_out_black_screen():
	var tween = create_tween()
	tween.tween_property($UI/BlackScreen, "color:a", 0.0, 0.5)
	await tween.finished
	$UI/BlackScreen.hide()


func _on_dialogue_started():
	player.set_movement_enabled(false)


func _on_dialogue_finished():
	player.set_movement_enabled(true)
	
	if $UI/BlackScreen.visible:
		await fade_out_black_screen()
