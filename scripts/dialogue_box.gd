extends Control

signal dialogue_started
signal dialogue_finished

@onready var portrait: TextureRect = $Portrait
@onready var name_label: Label = $Panel/MarginContainer/Content/SpeakerContainer/NameLabel
@onready var dialogue_text: RichTextLabel = $Panel/MarginContainer/Content/TextContainer/DialogueText
@onready var continue_label: Label = $Panel/MarginContainer/Content/TextContainer/ContinueLabel

@export var typing_speed = 40.0

var dialogue_lines: Array = []
var current_line_index = 0
var dialogue_active = false
var is_typing = false
var character_timer = 0.0


func _ready():
	hide()


func _process(delta):
	if not is_typing:
		return
	
	character_timer += typing_speed * delta
	
	var characters_to_show = int(character_timer)
	
	if characters_to_show > 0:
		character_timer -= characters_to_show
		
		dialogue_text.visible_characters = min(
			dialogue_text.visible_characters + characters_to_show,
			dialogue_text.get_total_character_count()
		)
	
	if dialogue_text.visible_characters >= dialogue_text.get_total_character_count():
		is_typing = false


func _input(event):
	if not dialogue_active:
		return
	
	if event.is_action_pressed("skip") and not event.is_echo():
		get_viewport().set_input_as_handled()
		end_dialogue()
		return
	
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		advance_dialogue()


func start_dialogue(lines: Array):
	if lines.is_empty():
		return
	
	dialogue_lines = lines
	current_line_index = 0
	dialogue_active = true
	dialogue_started.emit()
	
	show()
	display_current_line()


func display_current_line():
	var line = dialogue_lines[current_line_index]
	
	var speaker = str(line.get("speaker", ""))
	var text = str(line.get("text", ""))
	var texture = line.get("portrait") as Texture2D
	
	name_label.text = speaker
	name_label.visible = not speaker.is_empty()
	
	portrait.texture = texture
	portrait.visible = texture != null
	
	dialogue_text.text = text
	dialogue_text.visible_characters = 0
	
	character_timer = 0.0
	is_typing = true


func advance_dialogue():
	if is_typing:
		dialogue_text.visible_characters = -1
		is_typing = false
		return
	
	current_line_index += 1
	
	if current_line_index >= dialogue_lines.size():
		end_dialogue()
	else:
		display_current_line()


func end_dialogue():
	dialogue_active = false
	is_typing = false
	
	hide()
	dialogue_finished.emit()
