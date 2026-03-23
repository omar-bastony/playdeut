extends RigidBody2D

# 1. The magic signal that tells the level what word was just popped!
signal balloon_popped(word: String)

@export var wind_strength: float = 80.0
@export var wind_speed: float = 1.5

var is_popped: bool = false 
var time_passed: float = 0.0
var my_word: String = "" # We will store the word here to remember it

# --- MOVEMENT ---
func _physics_process(delta):
	if is_popped:
		return 
		
	time_passed += delta
	var smooth_wind = sin(time_passed * wind_speed) * wind_strength
	var random_gust = randf_range(-15.0, 15.0)
	
	apply_central_force(Vector2(smooth_wind + random_gust, 0))
	
	if global_position.y < -300:
		queue_free() 

# --- POPPING LOGIC ---
func _on_area_2d_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pop_balloon()

func pop_balloon():
	if is_popped:
		return 
		
	is_popped = true
	gravity_scale = 0 
	linear_velocity = Vector2.ZERO 
	
	# Hide the balloon visuals (Make sure these names match your Scene Tree!)
	$Sprite2D.hide() 
	$string.hide() 
	$label.hide() # Hide the text too!
	$PopParticles.emitting = true
	# $BalloonPop.play() # Uncomment when you add your sound file
	
	# 2. SHOUT THE WORD TO THE LEVEL!
	emit_signal("balloon_popped", my_word)
	
	await get_tree().create_timer(1.0).timeout 
	queue_free()

# --- SETUP FUNCTION ---
func set_data(text_to_display: String, bubble_color: Color):
	# Save the word so we can shout it later
	my_word = text_to_display 
	
	# Update visuals (Make sure node names match your Scene Tree!)
	$label/tag.text = text_to_display
	$Sprite2D.modulate = bubble_color 
	$PopParticles.color = bubble_color
