extends Node2D

signal transition_requested(destination: PackedScene, spawn_point: String)
signal battle_requested(battle_scene: PackedScene, encounter: Node)

func _ready():
	for entrance in $Entrances.get_children():
		if not entrance is Area2D:
			continue
		
		entrance.transition_requested.connect(_on_entrance_transition_requested)
	
	$EncounterTriggers/ThugEncounter.battle_requested.connect(_on_battle_requested)



func _on_entrance_transition_requested(destination: PackedScene, spawn_point: String):
	transition_requested.emit(destination, spawn_point)


func _on_battle_requested(battle_scene: PackedScene, encounter: Node):
	battle_requested.emit(battle_scene, encounter)
