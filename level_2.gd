extends Node2D

var balloon_scene = preload("res://balloon.tscn")

# One central dictionary for everything!
var color_dict = {
	"rot": Color.RED,
	"blau": Color.BLUE,
	"gelb": Color.YELLOW,
	"grün": Color.GREEN,
	"orange": Color.ORANGE,
	"lila": Color.PURPLE
}

var current_target_word: String = ""

func _ready() -> void:
	pick_new_target()

func pick_new_target() -> void:
	var all_words = color_dict.keys()
	current_target_word = all_words.pick_random()
	
	# Update the wooden sign's circle color
	$UI/woodsign/circle.modulate = color_dict[current_target_word]

# --- SPAWNING SYSTEM ---
# Make sure your Timer node's "timeout" signal is connected to this function!
func _on_timer_timeout():
	spawn_balloon()

func spawn_balloon():
	var new_balloon = balloon_scene.instantiate()
	
	# 1. Pick a random word and color from the dictionary
	var all_words = color_dict.keys()
	var chosen_word = all_words.pick_random()
	var chosen_color = color_dict[chosen_word]
	
	# 2. Set the balloon's data
	new_balloon.set_data(chosen_word, chosen_color)
	
	# 3. THE MAGIC BRIDGE: Connect the balloon's pop signal to our checking function!
	new_balloon.balloon_popped.connect(_on_balloon_popped)
	
	# 4. Calculate spawn position
	var screen_size = get_viewport_rect().size
	var random_x = randf_range(50.0, screen_size.x - 50.0)
	var spawn_y = screen_size.y + 150.0
	
	new_balloon.global_position = Vector2(random_x, spawn_y)
	add_child(new_balloon)

# --- THE GAME LOGIC ---
func _on_balloon_popped(popped_word: String):
	# Did they pop the correct balloon?
	if popped_word == current_target_word:
		print("CORRECT! You popped ", popped_word)
		# Add score here!
		
		pick_new_target() # Change the sign to a new color!
		
	else:
		print("WRONG! That was ", popped_word, ", not ", current_target_word)
		# Lose a life / Screen shake here!
