extends CharacterBody2D

@onready var anim = $AnimatedSprite2D

@export var walk_speed: float = 100.0
@export var run_speed: float = 200.0

var facing_direction := "Down"
var movement_enabled = true

func _physics_process(_delta):
	if movement_enabled:
		var input_direction = Input.get_vector(
			"left",
			"right",
			"up",
			"down"
		)
		
		if input_direction != Vector2.ZERO:
			if abs(input_direction.x) > abs(input_direction.y):
				if input_direction.x > 0:
					facing_direction = "Right"
				else:
					facing_direction = "Left"
			else:
				if input_direction.y > 0:
					facing_direction = "Down"
				else:
					facing_direction = "Up"
			
			anim.play("Walk" + facing_direction)
		else:
			anim.play("Idle" + facing_direction)
		
		var speed = walk_speed
		if Input.is_action_pressed("run"):
			speed = run_speed
		
		velocity = input_direction * speed
		move_and_slide()


func _unhandled_input(event):
	if event.is_action_pressed("interact") and movement_enabled:
		$PlayerInteractionArea.try_interact()


func set_movement_enabled(enabled: bool):
	movement_enabled = enabled
