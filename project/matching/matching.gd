extends Control

var num_cards: int = 0
var vocab_list : Array[Vocab] = [] 
var last_ptr : int = 0 # Location of most recently added vocab from full list
var fade_time : float = 0.3
var full_queue : Array[Vocab] = []  # The full vocab list with repeats
var buffer_queue : Array[Vocab] = []  # The vocab about to be added to the cards --Unnecessary?
var new_left_vocab : String
var new_right_vocab : String
var remaining_matches : int = 0
var deck_is_finished : bool = false
var num_repeats_in_deck : int = 2

signal show_results
signal combo_up
signal reset_combo

# The words that are currently in each card
var left_cards : Array[int] = [] 
var right_cards : Array[int] = []
var left_pool : Array[int] = [] #a pool of the empty positions in left_cards
var right_pool : Array[int] = [] #a pool of the empty positions in right_cards
var buffer_pool : Array[int] = [] #a pool of buffer positions that don't have anything pointing to them

func _load_deck() -> void:
	num_cards = 5
	deck_is_finished = false
	left_cards.resize(num_cards)
	right_cards.resize(num_cards)
	
	#Reset pools
	left_pool.clear()
	right_pool.clear()
	buffer_pool.clear()
	
	#Do twice for now, later 3 times or variable number
	var num_repeats = num_repeats_in_deck
	full_queue = Main.list_array.duplicate()
	if full_queue.size() < 3:
		num_repeats = 5
	for i in range(num_repeats - 1):
		full_queue += Main.list_array
	#full_queue += Main.list_array
	full_queue.shuffle()
	
	#Set max combo
	Match.max_combo = full_queue.size()
	
	remaining_matches = full_queue.size()
	
	#fill left_ and right_cards with 0-1, then shuffle
	for i in range(num_cards):
		left_cards[i] = i
		right_cards[i] = i
	left_cards.shuffle()
	right_cards.shuffle()
	
	last_ptr = num_cards - 1 #0 inclusive
	
	for i in range(num_cards):
		load_card(i)
		
	for voc_card in get_tree().get_nodes_in_group("vocab_cards"):
		voc_card.reset_button(0, true)
	#print(buffer_queue)

func load_card(i : int) -> void:
	%LeftVocabContainer.get_child(i).text = full_queue[left_cards[i]].english
	%RightVocabContainer.get_child(i).text = full_queue[right_cards[i]].japanese

func check_answer(lguess : int, rguess : int):
	#check if right and left match
	var l_vocab : Vocab = full_queue[left_cards[lguess-1]] #lguess STARTS FROM 1!
	var r_vocab : Vocab = full_queue[right_cards[rguess-1]]
	var l_btn = %LeftVocabContainer.get_child(lguess - 1)
	var r_btn = %RightVocabContainer.get_child(rguess - 1)
	#print(str(l_vocab) + ", " + str(r_vocab))
	
	# ------------  If CORRECT  ---------------
	if l_vocab.english == r_vocab.english and l_vocab.japanese == r_vocab.japanese:
		#print("Match: %d %d" % [lguess, rguess])
		remaining_matches -= 1
		get_next_pointer()
			
			#add empty array locations to pool and shuffle
		left_pool.push_back(lguess - 1)
		right_pool.push_back(rguess - 1)
		left_pool.shuffle()
		right_pool.shuffle()
		
		l_btn.change_color(true) # is_correct = true
		r_btn.change_color(true) # is_correct = true

		# --- increase combo --- #I feel like this should be somewhere else
		combo_up.emit()
		#%Combo_Text.text = "Combo x%s" % combo
		
		if remaining_matches <= 0:
			deck_is_finished = true
			show_results.emit()
		else:
			delayed_new_card()
		#print(buffer_queue)
	else: # if incorrect
		reset_combo.emit()
		l_btn.change_color(false)
		r_btn.change_color(false)
		#reset_button(0.2)
		#reset combo

func get_next_pointer():
	if last_ptr < full_queue.size() - 1:
		last_ptr += 1
		buffer_pool.push_back(last_ptr) #adds location of next word to be used in full_queue
		#print("Pushing " + str(last_ptr))
		buffer_pool.shuffle()

#func fade_out(left_btn : Button, right_btn : Button):
	#
	#var tween = create_tween()
	#tween.tween_property(left_btn, "modulate:a", 0, fade_time).finished
	#tween.set_parallel()
	#tween.tween_property(right_btn, "modulate:a", 0, fade_time).finished
func get_next_vocab():
	pass
	
func get_new_vocab(lr : String):
	if lr.to_upper() == "LEFT":
		return new_left_vocab
	else: #"RIGHT"
		return new_right_vocab

func delayed_new_card():#l_pos : int, r_pos : int):
	await get_tree().create_timer(fade_time + 0.4).timeout
	
	if not is_inside_tree() or buffer_pool.is_empty():
		return
	
	var left_pos : int = left_pool.pop_front()
	var right_pos : int = right_pool.pop_front() #Position in array, not value
	#print("Popping " + str(buffer_pool[0]) + " from " + str(buffer_pool))
	var queue_pos : int = buffer_pool.pop_front()
	var l_btn : Button = %LeftVocabContainer.get_child(left_pos)
	var r_btn : Button = %RightVocabContainer.get_child(right_pos)
	l_btn.fade_in()
	r_btn.fade_in()

	left_cards[left_pos] = queue_pos
	#print("Full Queue size: " + str(full_queue.size()))
	#print(str(queue_pos) + " out of" + var_to_str(buffer_pool))
	l_btn.text = full_queue[queue_pos].english
	
	##l_btn.modulate = Color(1,1,1,1)
	l_btn.disabled = false
	#print(%LeftVocabContainer.get_child(l_pos).name + " " + var_to_str(%LeftVocabContainer.get_child(l_pos).modulate))
	right_cards[right_pos] = queue_pos
	r_btn.text = full_queue[queue_pos].japanese
	##r_btn.modulate = Color(1,1,1,1)
	r_btn.disabled = false


# Add 3-5sec cooldown to allow more vocab to be added to buffer
func cooldown():
	pass
