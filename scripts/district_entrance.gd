extends Area2D

signal transition_requested(destination: PackedScene, spawn_point: String)

@export_file("*.tscn") var destination_scene_path: String
@export var destination_spawn_point: String

var has_triggered: bool = false

func _ready():
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D):
	if not body.is_in_group("player"):
		return
	
	if has_triggered:
		return
	
	var destination = load(destination_scene_path) as PackedScene
	
	if destination == null:
		push_error("Could not load destination scene: " + destination_scene_path)
		return
	
	if destination_spawn_point.is_empty():
		push_error("No destination spawn point assigned to: " + name)
		return
	
	has_triggered = true
	transition_requested.emit(destination, destination_spawn_point)
