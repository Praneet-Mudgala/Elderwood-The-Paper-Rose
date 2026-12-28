extends Node2D

signal vision_finished

@onready var apparition = $Apparition
@onready var apparition_sprite = $Apparition/AnimatedSprite2D
@onready var apparition_path = $ApparitionPath

@onready var ending_label = get_node("/root/Main/UI/EndingLabel")
@onready var dialogue_box = get_node("/root/Main/UI/DialogueBox")
@onready var player = get_node("/root/Main/Player")
@onready var black_screen = get_node("/root/Main/UI/VisionScreen")

@onready var white_rose = $"../Interactable/WhiteRose"

var flash_tween: Tween
var sequence_started = false


func _ready():
	apparition.hide()
	
	black_screen.hide()
	black_screen.color = Color(0, 0, 0, 0)
	
	white_rose.chapter_one_ended.connect(start_sequence)


func start_sequence():
	if sequence_started:
		return
	
	sequence_started = true
	
	player.set_movement_enabled(false)
	
	apparition.global_position = apparition_path.get_node("Point1").global_position
	apparition.show()
	
	black_screen.show()
	black_screen.color = Color(0, 0, 0, 0)
	
	start_screen_flicker()
	
	player.set_movement_enabled(true)
	
	apparition_sprite.play("WalkLeft")
	
	await move_apparition_to(
		apparition_path.get_node("Point2").global_position,
		"left"
	)
	
	await move_apparition_to(
		apparition_path.get_node("Point3").global_position,
		"down"
	)
	
	await move_apparition_to(
		apparition_path.get_node("Point4").global_position,
		"left"
	)
	
	await move_apparition_to(
		apparition_path.get_node("Point5").global_position,
		"down"
	)
	
	await move_apparition_to(
		apparition_path.get_node("Point6").global_position,
		"right"
	)
	
	await move_apparition_to(
		apparition_path.get_node("Point7").global_position,
		"down"
	)
	
	apparition.hide()
	
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()
	
	if dialogue_box and dialogue_box.visible:
		await dialogue_box.end_dialogue()
	
	black_screen.color = Color(0, 0, 0, 1)
	
	player.set_movement_enabled(false)
	
	await get_tree().create_timer(1.5).timeout
	
	ending_label.show()
	
	vision_finished.emit()


func start_screen_flicker():
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()
	
	flash_tween = create_tween()
	flash_tween.set_loops()
	
	flash_tween.tween_property(
		black_screen,
		"color:a",
		0.85,
		0.85
	)
	
	flash_tween.tween_property(
		black_screen,
		"color:a",
		0.15,
		0.12
	)
	
	flash_tween.tween_property(
		black_screen,
		"color:a",
		0.65,
		0.05
	)
	
	flash_tween.tween_property(
		black_screen,
		"color:a",
		0.0,
		0.15
	)


func move_apparition_to(destination: Vector2, direction: String):
	match direction:
		"left":
			apparition_sprite.play("WalkLeft")
			apparition_sprite.flip_h = false
		"right":
			apparition_sprite.play("WalkLeft")
			apparition_sprite.flip_h = true
		"down":
			apparition_sprite.play("WalkDown")
			apparition_sprite.flip_h = false
	
	var distance = apparition.global_position.distance_to(destination)
	var duration = distance / 50.0
	
	var movement = create_tween()
	
	movement.tween_property(
		apparition,
		"global_position",
		destination,
		duration
	).set_trans(Tween.TRANS_LINEAR)
	
	await movement.finished
