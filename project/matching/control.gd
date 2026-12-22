extends Node

var left_guess : int = 0 #1-5
var right_guess : int = 0 #1-5
var left_chosen : bool = false
var right_chosen : bool = false
var combo : int = 0
var max_combo : int = 0

var load_buffer_num : int = 0

func _ready() -> void:
	pass

func set_left_guess(guess : int):
	if left_chosen:
		left_chosen = false
		left_guess = 0
	else:
		left_chosen = true
		left_guess = guess
		if right_chosen:
			reset_chosen()
			%CardContainer.check_answer(left_guess, right_guess)
			

func set_right_guess(guess : int):
	if right_chosen:
		right_chosen = false
		right_guess = 0
	else:
		right_chosen = true
		right_guess = guess
		if left_chosen:
			reset_chosen()
			%CardContainer.check_answer(left_guess, right_guess)
			
	
func reset_chosen():
	left_chosen = false
	right_chosen = false

func combo_up():
	combo += 1
	if combo > max_combo:
		max_combo = combo
	%Combo_Text.text = "Combo x%s" % combo

func reset_combo():
	combo = 0
	%Combo_Text.text = "Combo x%s" % combo
# ----------------------------- CSV ----------------------------
