extends Node2D

@onready var player = $Player
@onready var dialogue_box = $UI/DialogueBox
@onready var notebook_menu = $UI/NotebookMenu

@export var c1_thug_battle_scene: PackedScene

var current_battle: Node = null
var current_district: Node = null
var current_objective = "Call your friend on the telephone."
var current_encounter: Node = null
var money = 100

func _ready() -> void:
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
		
		if notebook_menu.visible:
			notebook_menu.hide()
		else:
			update_notebook()
			notebook_menu.show()
		
		get_viewport().set_input_as_handled()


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
	player.set_movement_enabled(false)


func _on_dialogue_finished():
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


func set_objective(new_objective: String):
	current_objective = new_objective
	update_notebook()


func update_notebook():
	notebook_menu.update_notebook(current_objective, money, 10, 10)
