extends Node2D

signal chapter_one_ended


func _ready():
	$Interactable/WhiteRose.chapter_one_ended.connect(_on_chapter_ended)


func _on_chapter_ended():
	chapter_one_ended.emit()
