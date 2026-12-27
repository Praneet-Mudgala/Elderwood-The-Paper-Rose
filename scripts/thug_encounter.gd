extends Area2D

signal battle_requested(battle_scene: PackedScene, encounter: Node)

@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")

@export var thug_sprite: AnimatedSprite2D
@export var thug: Node2D
@export var stop_point: Marker2D

var encounter_started = false
var player: CharacterBody2D
var alley_position: Vector2


func _ready():
	body_entered.connect(_on_body_entered)
	
	thug_sprite.modulate.a = 0.0
	thug_sprite.play("IdleRight")
	
	alley_position = thug.global_position


func _on_body_entered(body: Node2D):
	if encounter_started:
		return
	
	if not body.is_in_group("player"):
		return
	
	encounter_started = true
	set_deferred("monitoring", false)
	
	player = body as CharacterBody2D
	
	await play_encounter_cutscene()



func play_encounter_cutscene():
	player.set_movement_enabled(false)
	
	dialogue_box.start_dialogue([
		{
			"speaker": "???",
			"text": "HEY! YOU!",
			
		},
		{
			"speaker": "Detective",
			"text": "Huh?",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		}
	])
	
	await dialogue_box.dialogue_finished
	
	thug_sprite.play("WalkRight")
	
	var emergence = create_tween()
	emergence.set_parallel(true)
	
	emergence.tween_property(
		thug,
		"global_position",
		stop_point.global_position,
		1.5
	)
	
	emergence.tween_property(
		thug_sprite,
		"modulate:a",
		1.0,
		1.5
	)
	
	await emergence.finished
	
	thug_sprite.play("IdleRight")
	
	dialogue_box.start_dialogue([
		{
			"speaker": "Thug",
			"text": "What are you doing out so late?",
			
		},
		{
			"speaker": "Detective",
			"text": "I'm just going home...",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Thug",
			"text": "Before that, could you hand over your wallet?"
			
		},
		{
			"speaker": "Detective",
			"text": "Look, I don't want any trouble...",
			"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
		},
		{
			"speaker": "Thug",
			"text": "I'll just take it myself!"
			
		}
	])
	
	await dialogue_box.dialogue_finished
	
	thug_sprite.play("WalkRight")
	thug_sprite.speed_scale = 2.0
	
	var charge = create_tween()
	
	charge.tween_property(
		thug,
		"global_position",
		player.global_position,
		0.5
	)
	
	await charge.finished
	
	thug_sprite.speed_scale = 1.0
	
	battle_requested.emit(load("res://scenes/c_1_thug_battle.tscn"), self)


func finish_encounter(victory: bool):
	player.set_movement_enabled(false)
	
	if victory:
		dialogue_box.start_dialogue([
			{
				"speaker": "Thug",
				"text": "Ugh...",
				
			},
			{
				"speaker": "Detective",
				"text": "Give me your money and get out of here.",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			}
		])
	else:
		dialogue_box.start_dialogue([
			{
				"speaker": "Thug",
				"text": "That's what I thought, now give me your money!",
				
			},
			{
				"speaker": "Detective",
				"text": "Damn it...",
				"portrait": load("res://assets/Protagonist/Portraits/McPortraitNeutral.png")
			}
		])
	
	await dialogue_box.dialogue_finished
	
	thug_sprite.play("WalkLeft")
	thug_sprite.speed_scale = 2.0
	
	var retreat = create_tween()
	retreat.set_parallel(true)
	
	retreat.tween_property(
		thug,
		"global_position",
		alley_position,
		1.5
	)
	
	retreat.tween_property(
		thug_sprite,
		"modulate:a",
		0.0,
		1.5
	)
	
	await retreat.finished
	
	thug_sprite.speed_scale = 1.0
	thug_sprite.play("IdleRight")
	
	player.set_movement_enabled(true)
