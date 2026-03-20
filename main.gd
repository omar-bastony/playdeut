extends Node2D

var apple_scene = preload("res://apple.tscn")

var score: int = 0
var lives: int = 3 # NEW: The player starts with 3 lives!

var vocabulary = [
	{"word": "Apfel", "article": "der", "image": "res://png/apple.png"},
	{"word": "Brot", "article": "das", "image": "res://png/bread.png"},
	{"word": "Banane", "article": "die", "image": "res://png/banana.png"},
	{"word": "Fisch", "article": "der", "image": "res://png/fish.png"},
	{"word": "Zitrone", "article": "die", "image": "res://png/lemon.png"},
	{"word": "Sandwich", "article": "das", "image": "res://png/sandwich.png"},
	{"word": "Fleisch", "article": "das", "image": "res://png/meat.png"},
]

var high_score: int = 0
const SAVE_FILE: String = "user://highscore.save" # The location of our save file!

func add_score(points: int) -> void:
	score += points
	$UI/ScoreLabel.text = "Score: " + str(score)
	$UI/ScoreLabel.scale = Vector2(1.5, 1.5)
	var tween = create_tween()
	tween.tween_property($UI/ScoreLabel, "scale", Vector2(1.0, 1.0), 0.2)
	
	# NEW: Did we beat the High Score?
	if score > high_score:
		high_score = score # Update the variable
		$UI/HighScoreLabel.text = "High Score: " + str(high_score) # Update the UI
		save_high_score() # Save it to the hard drive instantly!
	
	# INCREASING DIFFICULTY
	if score > 0 and score % 50 == 0:
		if $Timer.wait_time > 0.8: 
			$Timer.wait_time -= 0.2
			print("SPEED UP! New spawn time: ", $Timer.wait_time)


# UPDATED: The Referee now takes the cauldron_node as a 3rd piece of info!
func check_answer(item: Area2D, cauldron_type: String, cauldron_node: Area2D) -> void:
	# THE FOOLPROOF LOCK: If it's already been scored, stop immediately!
	if item.has_been_scored == true:
		return 
	
	# Lock it so the other cauldron can't score it!
	item.has_been_scored = true 
	
	var german_word = item.get_node("Label").text 
	
	if item.correct_article == cauldron_type:
		add_score(10) 
		$right.play() # Using your custom node name!
		# ONLY FIRE PARTICLES ON A CORRECT ANSWER!
		cauldron_node.get_node("CPUParticles2D").emitting = true 
	else:
		$wrong.play() # Using your custom node name!
		lose_life() 
		# TRIGGER THE NEW WRONG EFFECT!
		wrong_answer_effect(cauldron_node)
		
	item.queue_free()

# NEW: The "Wrong Answer" Cauldron Wiggle!
func wrong_answer_effect(cauldron: Area2D) -> void:
	var original_x = cauldron.position.x
	var tween = create_tween()
	# Rapidly shake the cauldron left and right to say "NOPE!"
	tween.tween_property(cauldron, "position:x", original_x - 15, 0.05)
	tween.tween_property(cauldron, "position:x", original_x + 15, 0.05)
	tween.tween_property(cauldron, "position:x", original_x - 15, 0.05)
	tween.tween_property(cauldron, "position:x", original_x, 0.05)

func lose_life() -> void:
	lives -= 1
	
	var dying_heart: TextureRect
	
	# Since you want them to disappear Left to Right:
	if lives == 2:
		dying_heart = $UI/HeartsBox/Heart1 # Left-most heart dies first
	elif lives == 1:
		dying_heart = $UI/HeartsBox/Heart2 # Middle heart dies second
	elif lives == 0:
		dying_heart = $UI/HeartsBox/Heart3 # Right-most heart dies last
		
	if dying_heart != null:
		# FIX 1: Ask Godot for the flawless global center of the UI element
		var exact_center = dying_heart.get_global_rect().get_center()
		
		# Teleport the explosion and fire!
		$UI/HeartExplosion.global_position = exact_center
		$UI/HeartExplosion.emitting = true
		
		# FIX 2: Make the heart fully transparent (Alpha = 0) 
		# This hides it without destroying the HBoxContainer layout!
		dying_heart.modulate.a = 0.0 
	
	if lives <= 0:
		trigger_game_over()

func trigger_game_over() -> void:
	$Timer.stop() 
	$UI/GameOverPanel.visible = true 
	get_tree().call_group("ingredients", "queue_free")
	
func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_timer_timeout() -> void:
	var new_apple = apple_scene.instantiate()
	
	var random_index = randi() % vocabulary.size()
	var chosen_vocab = vocabulary[random_index]
	
	new_apple.correct_article = chosen_vocab["article"]
	new_apple.get_node("Label").text = chosen_vocab["word"]
	
	var new_texture = load(chosen_vocab["image"])
	new_apple.get_node("Sprite2D").texture = new_texture
	
	var random_x = randf_range(100.0, 620.0)
	new_apple.position = Vector2(random_x, -50) 
	
	add_child(new_apple)


# --- HIGH SCORE SYSTEM ---

# This runs automatically the second the game starts!
func _ready() -> void:
	load_high_score()
	$UI/HighScoreLabel.text = "High Score: " + str(high_score)

func load_high_score() -> void:
	# Check if a save file actually exists (it won't the very first time they play!)
	if FileAccess.file_exists(SAVE_FILE):
		# Open the file in READ mode and grab the number inside
		var file = FileAccess.open(SAVE_FILE, FileAccess.READ)
		high_score = file.get_var()
	else:
		high_score = 0

func save_high_score() -> void:
	# Open the file in WRITE mode (this automatically creates it or overwrites the old one)
	var file = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	file.store_var(high_score)

# --- UPDATED CAULDRON SIGNALS ---
func _on_der_cauldron_area_entered(area: Area2D) -> void:
	check_answer(area, "der", $DerCauldron)

func _on_die_cauldron_area_entered(area: Area2D) -> void:
	check_answer(area, "die", $DieCauldron)

func _on_das_cauldron_area_entered(area: Area2D) -> void:
	check_answer(area, "das", $DasCauldron)
