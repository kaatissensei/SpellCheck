#card_script.gd
extends Button

var fade_time : float
var default_theme : Theme = load("res://match_button.tres")
var correct_theme : Theme = load("res://matching/match_correct_theme.tres")
var incorrect_theme : Theme = load("res://matching/match_incorrect_theme.tres")

func _ready() -> void:
	fade_time = %CardContainer.fade_time
	
func change_color(is_correct : bool):
	#change to green or red
	if is_correct:
		theme = correct_theme
		disabled = true
		fade_out()
	else:
		theme = incorrect_theme
		#print("Incorrect.")
		reset_button(0.2)


func fade_out():
	var tween = create_tween()
	
	tween.tween_property(self, "modulate:a", 0, fade_time)

func fade_in() -> void:
	var tween = create_tween()
	
	reset_button(0)
	await tween.tween_property(self, "modulate:a", 1, fade_time).set_delay(0.3).finished


func reset_button(delay : float = 0, reset_alpha = false):
	#Don't change modulate here - need to ensure there is a next card
	#Or not. I'm a comment, not a cop.
	#But seriously, here is too soon.
	#if %CardContainer.buffer_pool.size() > 0:
	#modulate = Color(1,1,1,1)
		
	if delay > 0:
		await get_tree().create_timer(delay).timeout
	
	if reset_alpha:
		modulate.a = 1
		
	
	theme = default_theme
	button_pressed = false
	release_focus()
	
