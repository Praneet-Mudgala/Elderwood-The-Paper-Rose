extends Area2D

var nearby_interactables: Array[Area2D] = []


func _ready():
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D):
	if area.is_in_group("interactables"):
		nearby_interactables.append(area)


func _on_area_exited(area: Area2D):
	nearby_interactables.erase(area)


func try_interact():
	var is_valid = func(area): return is_instance_valid(area)
	nearby_interactables = nearby_interactables.filter(is_valid)
	
	if nearby_interactables.is_empty():
		return
	
	var closest_area: Area2D = null
	var closest_distance = INF
	
	for area in nearby_interactables:
		var distance = global_position.distance_to(area.global_position)
		
		if distance < closest_distance:
			closest_distance = distance
			closest_area = area
	
	if closest_area and closest_area.has_method("interact"):
		closest_area.interact()
