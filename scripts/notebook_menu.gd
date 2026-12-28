extends Control

@onready var objective_label = $PanelContainer/MarginContainer/VBoxContainer/ObjectiveLabel

@onready var attack_label = $PanelContainer/MarginContainer/VBoxContainer/StatsContainer/AttackLabel
@onready var speed_label = $PanelContainer/MarginContainer/VBoxContainer/StatsContainer/SpeedLabel
@onready var money_label = $PanelContainer/MarginContainer/VBoxContainer/StatsContainer/MoneyLabel

@onready var move_labels: Array[Label] = [
	$PanelContainer/MarginContainer/VBoxContainer/MovesContainer/Move1Label,
	$PanelContainer/MarginContainer/VBoxContainer/MovesContainer/Move2Label,
	$PanelContainer/MarginContainer/VBoxContainer/MovesContainer/Move3Label,
	$PanelContainer/MarginContainer/VBoxContainer/MovesContainer/Move4Label,
]

var moves: Array[Dictionary] = [
	{
		"name": "Punch",
		"min_power": 1,
		"max_power": 5,
		"accuracy": 100,
		"speed_modifier": -1
	},
	{
		"name": "Heavy Strike",
		"min_power": 5,
		"max_power": 10,
		"accuracy": 80,
		"speed_modifier": -3
	},
	{
		"name": "Quick Jab",
		"min_power": 1,
		"max_power": 3,
		"accuracy": 95,
		"speed_modifier": 5
	},
	{
		"name": "Desperation",
		"min_power": 1,
		"max_power": 30,
		"accuracy": 60,
		"speed_modifier": -5
	}
]


func _ready():
	hide()
	update_notebook("Call your friend with the telephone.", 100, 10, 10)


func update_notebook(objective: String, money: int, attack: int, speed: int):
	objective_label.text = "Objective: " + objective
	attack_label.text = "Attack: " + str(attack)
	speed_label.text = "Speed: " + str(speed)
	money_label.text = "Money: $" + str(money)
	
	for i in range(moves.size()):
		var move = moves[i]
		
		var speed_modifier = int(move["speed_modifier"])
		
		move_labels[i].text = (
			str(move["name"]) +
			" | Power: " + str(move["min_power"]) + "-" + str(move["max_power"]) +
			" | Accuracy: " + str(move["accuracy"]) + "%" +
			" | Speed: " + str(speed_modifier)
		)
