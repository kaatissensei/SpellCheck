extends Control

var left_guess : int = 0 #1-5
var right_guess : int = 0 #1-5
var left_chosen : bool = false
var right_chosen : bool = false

var load_buffer_num : int = 0

#signal show_score

func _ready() -> void:
	%CardContainer.combo_up.connect(combo_up)
	%CardContainer.reset_combo.connect(reset_combo)
	%CardContainer.show_results.connect(show_results)
	

func start_matching():
	reset()
	set_results_visible(false)
	$MarginContainer/CardContainer._load_deck()

func reset():
	#enable all buttons
	for btn in get_tree().get_nodes_in_group("vocab_cards"):
		btn.disabled = false
	
	reset_combo()

func set_left_guess(guess : int):
	if left_chosen:
		left_chosen = false
		Main.left_guess = 0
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

func show_results():
	%Results.visible = true

func combo_up():
	update_combo(Match.combo + 1)

func reset_combo():
	update_combo(0)

func update_combo(new_combo: int):
	Match.combo = new_combo
	%Combo_Text.text = "Combo x%s" % new_combo

func set_results_visible(mieru: bool):
	%Results.visible = mieru

#func relay_show_score():
	#show_score.emit()
