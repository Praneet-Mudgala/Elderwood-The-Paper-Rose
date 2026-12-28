extends Node2D

signal battle_finished(victory: bool)

@onready var detective_sprite = $Characters/Detective/AnimatedSprite2D
@onready var thug_sprite = $Characters/Thug/AnimatedSprite2D

@onready var player_name = $UI/PlayerStatus/NameLabel
@onready var player_hp_label = $UI/PlayerStatus/HPLabel
@onready var player_hp_bar = $UI/PlayerStatus/HPBar

@onready var enemy_name = $UI/EnemyStatus/NameLabel
@onready var enemy_hp_label = $UI/EnemyStatus/HPLabel
@onready var enemy_hp_bar = $UI/EnemyStatus/HPBar

@onready var action_menu = $UI/ActionMenu
@onready var fight_button = $UI/ActionMenu/FightButton
@onready var defend_button = $UI/ActionMenu/DefendButton
@onready var bag_button = $UI/ActionMenu/BagButton

@onready var move_menu = $UI/MoveMenu
@onready var move_buttons: Array[Button] = [
	$UI/MoveMenu/Move1Button,
	$UI/MoveMenu/Move2Button,
	$UI/MoveMenu/Move3Button,
	$UI/MoveMenu/Move4Button
]
@onready var move_back_button = $UI/MoveMenu/BackButton

@onready var bag_menu = $UI/BagMenu
@onready var healing_item_button = $UI/BagMenu/HealingItemButton
@onready var bag_back_button = $UI/BagMenu/BackButton

@onready var message_label = $UI/BattleDialogue/PanelContainer/MessageLabel

var player_max_hp = 100
var player_hp = 100
var player_attack = 10
var player_defense = 3
var player_speed = 10

var enemy_max_hp = 80
var enemy_hp = 80
var enemy_attack = 8
var enemy_defense = 1
var enemy_speed = 8

var heal_amount = 25
var healing_items = 2

var is_defending = false
var is_player_turn = true
var battle_over = false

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

var enemy_moves: Array[Dictionary] = [
	{
		"name": "Swing",
		"min_power": 1,
		"max_power": 4,
		"accuracy": 100,
		"speed_modifier": -1
	},
	{
		"name": "Wild Swing",
		"min_power": 5,
		"max_power": 9,
		"accuracy": 80,
		"speed_modifier": -3
	},
	{
		"name": "Sneaky Blow",
		"min_power": 1,
		"max_power": 3,
		"accuracy": 95,
		"speed_modifier": 5
	},
	{
		"name": "Dirty Tactic",
		"min_power": 1,
		"max_power": 30,
		"accuracy": 60,
		"speed_modifier": -5
	}
]



func _ready():
	fight_button.pressed.connect(_on_fight_pressed)
	defend_button.pressed.connect(_on_defend_pressed)
	bag_button.pressed.connect(_on_bag_pressed)
	
	move_back_button.pressed.connect(_on_move_back_pressed)
	bag_back_button.pressed.connect(_on_bag_back_pressed)
	healing_item_button.pressed.connect(_on_healing_item_pressed)
	
	for i in range(move_buttons.size()):
		move_buttons[i].pressed.connect(_on_move_pressed.bind(i))
		move_buttons[i].text = moves[i]["name"]
	
	player_name.text = "Detective"
	enemy_name.text = "Thug"
	
	message_label.text = "The thug charges you!"
	
	detective_sprite.play("Idle")
	thug_sprite.play("Idle")
	
	show_action_menu()
	update_ui()



func update_ui():
	player_hp_bar.max_value = player_max_hp
	player_hp_bar.value = player_hp
	player_hp_label.text = str(player_hp) + "/" + str(player_max_hp)
	
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	enemy_hp_label.text = str(enemy_hp) + "/" + str(enemy_max_hp)
	
	fight_button.disabled = not is_player_turn or battle_over
	defend_button.disabled = not is_player_turn or battle_over
	bag_button.disabled = not is_player_turn or battle_over
	
	for button in move_buttons:
		button.disabled = not is_player_turn or battle_over
	
	healing_item_button.disabled = healing_items <= 0 or not is_player_turn or battle_over
	
	if healing_items > 0:
		healing_item_button.text = "Bandages x" + str(healing_items)
	else:
		healing_item_button.text = "Out of bandages!"



func show_action_menu():
	action_menu.show()
	move_menu.hide()
	bag_menu.hide()



func show_move_menu():
	action_menu.hide()
	move_menu.show()
	bag_menu.hide()



func show_bag_menu():
	action_menu.hide()
	move_menu.hide()
	bag_menu.show()



func _on_fight_pressed():
	if not is_player_turn or battle_over:
		return
	
	show_move_menu()
	message_label.text = "Choose a move."



func _on_move_back_pressed():
	if not is_player_turn or battle_over:
		return
	
	show_action_menu()
	message_label.text = "Fend off the thug or lose your money!"



func _on_move_pressed(move_index: int):
	if not is_player_turn or battle_over:
		return
	
	if move_index < 0 or move_index >= moves.size():
		return
	
	var selected_move = moves[move_index]
	
	var player_action = {
		"type": "attack",
		"move": selected_move,
		"speed_modifier": selected_move["speed_modifier"]
	}
	
	await start_round(player_action)



func _on_defend_pressed():
	if not is_player_turn or battle_over:
		return
	
	var player_action = {
		"type": "defend",
		"speed_modifier": 3
	}
	
	await start_round(player_action)




func _on_bag_pressed():
	if not is_player_turn or battle_over:
		return
	
	show_bag_menu()
	message_label.text = "Choose an item."



func _on_bag_back_pressed():
	if not is_player_turn or battle_over:
		return
	
	show_action_menu()
	message_label.text = "Fend off the thug or lose your money!"



func _on_healing_item_pressed():
	if not is_player_turn or battle_over:
		return
	
	if healing_items <= 0:
		message_label.text = "You're out of items!"
		return
	
	if player_hp >= player_max_hp:
		message_label.text = "Your HP is already full!"
		return
	
	var player_action = {
		"type": "item",
		"speed_modifier": 3
	}
	
	await start_round(player_action)



func start_round(player_action: Dictionary):
	if not is_player_turn or battle_over:
		return
	
	is_player_turn = false
	
	action_menu.hide()
	move_menu.hide()
	bag_menu.hide()
	
	var enemy_move = enemy_moves.pick_random()
	
	var enemy_action = {
		"type": "attack",
		"move": enemy_move,
		"speed_modifier": enemy_move["speed_modifier"]
	}
	
	var player_action_speed = (
		player_speed + int(player_action["speed_modifier"])
	)
	
	var enemy_action_speed = (
		enemy_speed + int(enemy_action["speed_modifier"])
	)
	
	var player_goes_first = true
	
	if player_action_speed > enemy_action_speed:
		player_goes_first = true
	elif player_action_speed < enemy_action_speed:
		player_goes_first = false
	else:
		player_goes_first = randi_range(0, 1) == 0
	
	if player_goes_first:
		message_label.text = "You are faster! You move first!"
	else:
		message_label.text = "The thug is faster! He moves first!"
	
	update_ui()
	
	await get_tree().create_timer(0.5).timeout
	
	if player_goes_first:
		await execute_player_action(player_action)
		if enemy_hp <= 0:
			finish_battle(true)
			return
		
		await execute_enemy_action(enemy_action)
		if player_hp <= 0:
			finish_battle(false)
			return
	else:
		await execute_enemy_action(enemy_action)
		if player_hp <= 0:
			finish_battle(false)
			return
		
		await execute_player_action(player_action)
		if enemy_hp <= 0:
			finish_battle(true)
			return
	
	is_player_turn = true
	message_label.text = "What will you do?"
	
	show_action_menu()
	update_ui()



func execute_player_action(player_action: Dictionary):
	var action_type: String = player_action["type"]
	
	if action_type == "attack":
		var selected_move: Dictionary = player_action["move"]
		var move_name: String = selected_move["name"]
		var accuracy: int = selected_move["accuracy"]
		
		message_label.text = "You used " + move_name + "!"
		
		await get_tree().create_timer(0.5).timeout
		
		var accuracy_roll = randi_range(1, 100)
		
		if accuracy_roll > accuracy:
			message_label.text = move_name + " missed..."
			
			await get_tree().create_timer(0.5).timeout
			return
		
		var move_power = randi_range(selected_move["min_power"], selected_move["max_power"])
		
		var damage = calculate_damage(player_attack, move_power, enemy_defense)
		
		enemy_hp = maxi(enemy_hp - damage, 0)
		
		update_ui()
		
		message_label.text = move_name + " landed! You dealt " + str(damage) + " damage!"
		
		play_animation(detective_sprite, "Attack")
		play_animation(thug_sprite, "Damage")
		
		await get_tree().create_timer(0.5).timeout
	
	elif action_type == "defend":
		is_defending = true
		
		message_label.text = "You brace yourself for the thug's next attack!"
		
		await get_tree().create_timer(0.5).timeout
	
	elif action_type == "item":
		if healing_items <= 0:
			return
		
		healing_items -= 1
		
		var actual_healing = mini(heal_amount, player_max_hp - player_hp)
		
		player_hp += actual_healing
		
		update_ui()
		
		message_label.text = "You used a bandage and restored " + str(actual_healing) + " health!"
		
		await get_tree().create_timer(0.5).timeout



func execute_enemy_action(enemy_action: Dictionary):
	var selected_move: Dictionary = enemy_action["move"]
	var move_name: String = selected_move["name"]
	var accuracy: int = selected_move["accuracy"]
	
	message_label.text = "The thug used " + move_name + "!"
	
	await get_tree().create_timer(0.5).timeout
	
	var accuracy_roll = randi_range(1, 100)
	
	if accuracy_roll > accuracy:
		message_label.text = move_name + " missed!"
		
		is_defending = false
		
		await get_tree().create_timer(0.5).timeout
		return
	
	var move_power = randi_range(selected_move["min_power"], selected_move["max_power"])
	var damage = calculate_damage(enemy_attack, move_power, player_defense)
	
	if is_defending:
		damage = int(ceil(damage / 2.0))
		is_defending = false
	
	player_hp = maxi(player_hp - damage, 0)
	
	update_ui()
	
	message_label.text = move_name + " landed! The thug dealt " + str(damage) + " damage!"
	
	play_animation(detective_sprite, "Damage")
	play_animation(thug_sprite, "Attack")
	
	await get_tree().create_timer(0.5).timeout



func calculate_damage(attacker_damage: int, move_power: int, target_defense: int) -> int:
	return maxi(attacker_damage + move_power - target_defense, 1)



func finish_battle(victory: bool):
	if battle_over:
		return
	
	battle_over = true
	
	action_menu.hide()
	move_menu.hide()
	bag_menu.hide()
	
	if victory:
		message_label.text = "You defeated the thug!"
	else:
		message_label.text = "You were defeated..."
	
	update_ui()
	
	await get_tree().create_timer(1).timeout
	
	battle_finished.emit(victory)



func play_animation(anim_sprite: AnimatedSprite2D, anim_name: String):
	anim_sprite.play(anim_name)
	await anim_sprite.animation_finished
	anim_sprite.play("Idle")
