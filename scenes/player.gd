extends CharacterBody2D

@onready var anim = $AnimatedSprite2D

@export var speed: float = 100.0

var facing_direction := "down"


func _physics_process(_delta):
	var input_direction = Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)
	
	if input_direction != Vector2.ZERO:
		if abs(input_direction.x) > abs(input_direction.y):
			if input_direction.x > 0:
				facing_direction = "right"
			else:
				facing_direction = "left"
		else:
			if input_direction.y > 0:
				facing_direction = "down"
			else:
				facing_direction = "up"
		
		anim.play("Walk" + facing_direction)
	else:
		anim.play("Idle" + facing_direction)
	
	velocity = input_direction * speed
	move_and_slide()
