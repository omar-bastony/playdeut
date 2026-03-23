extends Area2D

@export var fall_speed: float = 300.0

# This holds the correct answer for this specific object!
var correct_article: String = "der" 

# NEW: A lock to prevent double-scoring!
var has_been_scored: bool = false

# NEW: A memory switch so the apple knows if we are holding it
var is_dragging: bool = false 

func _process(delta: float) -> void:
	# THE SHIELD: If Godot has already ripped this out of the world, stop running math!
	if not is_inside_tree():
		return

	# The apple always keeps falling down
	position.y += fall_speed * delta
	
	# If we are holding it, snap to mouse, but CLAMP it within the screen bounds!
	if is_dragging:
		var mouse_x = get_global_mouse_position().x
		
		# 1. Ask Godot how wide the text box currently is
		var text_width = $Label.size.x
		
		# 2. Calculate the safe borders based on half the text width (plus a 10px buffer!)
		var left_wall = (text_width / 2.0) + 10.0
		var right_wall = 720.0 - (text_width / 2.0) - 10.0
		
		# 3. Clamp using our new dynamic walls!
		position.x = clamp(mouse_x, left_wall, right_wall)
	
	# Delete it if it falls off the screen
	if position.y > 1400:
		set_process(false) # Turn off this _process loop immediately!
		call_deferred("queue_free") # Politely wait in line to be deleted

# --- INPUT SIGNALS ---

# This triggers when we click/touch directly ON the Apple
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event.pressed:
			is_dragging = true

# This triggers when we let go of the click/touch ANYWHERE on the screen
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if not event.pressed:
			is_dragging = false
