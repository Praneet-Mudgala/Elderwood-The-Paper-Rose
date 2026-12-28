extends Node2D

# ReadMe
#
## Elderwood
### Made by Praneet Mudgala for Hack Club Terra Week 10 in Godot 4.8
#
#This is a supernatural RPG about finding a strange serial killer in a small town.
#A detective finds a lead on an old abandonded case in his home town, Elderwood, of
#a string of murders. The only marking detail was a paper origami rose left at the crime scene.
#The detective decides to travel back to Elderwood to solve the case.
#
#Currently only chapter 1 is playable, with a few things to do and one battle scene, and then an
#ending cutscene.
#
#You can play the game in your browser here!: 
#
### Controls
#WASD / Arrow-Keys: Movement in the overworld
#Shift: Run in the overworld
#Enter: Skip dialogue
#Z: Interact / Confirm
#X: Back
#C: Open notebook
#Mouse: Click buttons in a battle.
#
### Notes
#For this week only chapter 1 of the game was finished and it is really short. I had planned to add
#a lot more but because this was Christmas week I did not really have time or motivation
#to fully do what I had planned. I had planned to make you actually investigate around the town and to
#have real NPCs that you need to talk to and look into. I had also planned a more complex battle system
#with supernatural powers.
#
### Source code
#To look at the source code or run the game locally:
#1. Clone or download this repository.
#2. Import the project.godot file into Godot Engine 4.8.

@onready var player = $Player
@onready var dialogue_box = $UI/DialogueBox
@onready var notebook_menu = $UI/NotebookMenu

@export var c1_thug_battle_scene: PackedScene

var game_ended = false
var current_battle: Node = null
var current_district: Node = null
var current_objective = "Call your friend on the telephone."
var current_encounter: Node = null
var money = 100

func _ready() -> void:
	get_tree().paused = false
	
	$Player/Camera2D.enabled = true
	
	dialogue_box.dialogue_started.connect(_on_dialogue_started)
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	
	current_district = $WorldContainer.get_child(0)
	
	connect_district_signals(current_district)
	
	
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


func _unhandled_input(event):
	if event.is_action_pressed("notebook"):
		if current_battle != null:
			return
		
		toggle_notebook()
		
		get_viewport().set_input_as_handled()


func toggle_notebook():
	if game_ended or dialogue_box.visible:
		return
	
	if notebook_menu.visible:
		close_notebook()
	else:
		open_notebook()


func open_notebook():
	if game_ended or dialogue_box.visible:
		return
	
	notebook_menu.show()
	player.set_movement_enabled(false)


func close_notebook():
	notebook_menu.hide()
	
	if not dialogue_box.visible and not game_ended:
		player.set_movement_enabled(true)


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
	
	current_district = new_district
	
	connect_district_signals(current_district)
	
	var spawn = new_district.get_node("Entrances/" + spawn_point) as Marker2D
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
	close_notebook()
	player.set_movement_enabled(false)


func _on_dialogue_finished():
	if not game_ended:
		player.set_movement_enabled(true)
	
	if $UI/BlackScreen.visible:
		await fade_out_black_screen()


func _on_battle_requested(battle_scene: PackedScene, encounter: Node):
	if current_battle != null:
		return
	
	if battle_scene == null:
		push_error("Battle scene is missing!")
		return
	
	current_encounter = encounter
	
	player.set_movement_enabled(false)
	$WorldContainer.hide()
	player.hide()
	$Player/Camera2D.enabled = false
	
	current_battle = battle_scene.instantiate()
	$BattleContainer.add_child(current_battle)
	
	current_battle.battle_finished.connect(_on_battle_finished)


func _on_battle_finished(victory: bool):
	if current_battle == null:
		return
	
	current_battle.queue_free()
	current_battle = null
	
	if victory:
		money += 100
	else:
		money -= 100
	
	update_notebook()
	
	$WorldContainer.show()
	player.show()
	$Player/Camera2D.enabled = true
	
	if current_encounter != null:
		await current_encounter.finish_encounter(victory)
		current_encounter = null
	else:
			player.set_movement_enabled(true)


func connect_district_signals(district: Node):
	if district.has_signal("transition_requested"):
		district.transition_requested.connect(_on_transition_requested)
	
	if district.has_signal("battle_requested"):
		district.battle_requested.connect(_on_battle_requested)
	
	if district.has_signal("objective_changed"):
		district.objective_changed.connect(set_objective)
	
	if district.has_signal("vision_finished"):
		district.vision_finished.connect(end_game)


func set_objective(new_objective: String):
	current_objective = new_objective
	update_notebook()


func update_notebook():
	notebook_menu.update_notebook(current_objective, money, 10, 10)


func end_game():
	if game_ended:
		return
	
	game_ended = true
	notebook_menu.hide()
	player.set_movement_enabled(false)
	get_tree().paused = true
