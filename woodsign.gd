extends Sprite2D

@export var swing_speed: float = 3.0
@export var swing_angle: float = 10.0 # How far it swings in degrees

var time: float = 0.0

func _process(delta: float) -> void:
	time += delta
	# sin() goes smoothly back and forth between -1 and 1 over time
	var current_swing = sin(time * swing_speed) * swing_angle
	
	# Apply the rotation (Godot uses radians, so we convert it)
	rotation = deg_to_rad(current_swing)
