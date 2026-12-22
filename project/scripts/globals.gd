extends Node

var use_db : bool = true
var use_my_list : bool = false
var csvFile
var default_lists
var csv_array = []
var unit_array : Array[Array]
var list_array : Array[Vocab]

var record_times_array : Array[Dictionary]

var game_paused : bool = false

var current_grade : int
var current_unit : String
var current_page : int
var current_screen : String #This should be an enum
var wait_time : float
var current_record : Dictionary

var vietnamese_on : bool

var my_lists_path = "user://My_SpellCheck_lists.json"
var times_path = "user://RecordTimes.json"

var TIMER_DISPLAY : Control
var SAVE_MANAGER : Control

enum Game_Mode {study = 0, timed = 1, test = 2, matching = 3}
@export var game_mode = Game_Mode.study

var custom_lists : Array

func _ready() -> void:
	wait_time = 180

func set_game_mode(new_game_mode : Game_Mode):
	game_mode = new_game_mode

func set_list_ids(grade: int = current_grade, unit: String = current_unit, page_num: int = current_page):
	current_grade = grade
	current_unit = unit.substr(0, 3).replace("-", "").replace("(", "")
	current_page = page_num
	if game_mode == 1 or game_mode == 3:
		check_for_record()

func check_for_record():
	var time_var : String
	var score_var : String
	var perfect_var : String
	match game_mode:
		1: 
			time_var = "time"
			score_var = "time_score"
			perfect_var = "time_is_perfect"
		3:
			time_var = "match_time"
			score_var = "match_combo"
			perfect_var = "match_is_perfect"
	
	current_record.clear()
	for record in record_times_array:
		if record["grade"] == current_grade and record["unit"] == current_unit and record["page_num"] == current_page:
			current_record = {"best_time": record[time_var], "best_score": record[score_var], "best_is_perfect": record[perfect_var]}
			return

func convert_to_vocab():
	var vocab_array : Array
	for v in range(csv_array.size()):
		if (type_string(typeof(csv_array[v])) == "String"):
			vocab_array = csv_array[v].split(",")
		else:
			vocab_array = csv_array[v] #PackedStringArray
		var string_array: Array[String]
		string_array.assign(vocab_array)
		var new_vocab : Vocab = Vocab.new(string_array)
			#new_vocab.populate_vocab(vocab_array)
		list_array.push_back(new_vocab)
			
		##var csv_line_len = 4
		##for i in range(csv_array.size()):
			##var arr = csv_array.slice(i,i+csv_line_len)[0]
			#Assign variables here
				#questions[i] = arr[0]
				#answers[i] = int(arr[1])

func set_list_array(new_array: Array):
	list_array.clear()
	list_array.assign(new_array)

func array_to_str(array: Array, limit: int = 100, include_header: bool = false, custom_pg: int = 0) -> String:
	var pg : int
	var arr_str : String
	if !use_my_list:
		pg = array[0].page_num
	else:
		pg = custom_pg
	if include_header:
		if !use_my_list:
			arr_str = "NEW WORDS p" + str(pg) + "\n"
		else:
			#arr_str = "My List " + str(pg) + "\n"
			arr_str = get_tree().get_root().get_node("SpellCheck/CanvasLayer/MyList").my_lists[pg].Name + "\n"
	
	if array.size() < limit:
		for v in array:
			arr_str = arr_str + v.english + "\n"
	else:
		for i in range(limit):
			arr_str = arr_str + array[i].english + "\n"
		arr_str = arr_str + "\n..."
	arr_str.strip_edges()
	return arr_str

#add a new record
func add_record_time(grade: int, unit: String, page_num: int, time: float, score: int, is_perfect: bool) -> void:
	var new_record: Dictionary
	
	if game_mode == 3: #matching
		new_record = {
			"grade": grade,
			"unit": unit,
			"page_num": page_num,
			"time": 0,
			"time_score": 0,
			"time_is_perfect": false,
			"match_time": time,
			"match_combo": score,
			"match_is_perfect": is_perfect
		}
	else:
		new_record = {
			"grade": grade,
			"unit": unit,
			"page_num": page_num,
			"time": time,
			"time_score": score,
			"time_is_perfect": is_perfect,
			"match_time": 0,
			"match_combo": 0,
			"match_is_perfect": false
		}
	record_times_array.append(new_record)

func submit_time(new_time: float, new_score: int, is_perfect : bool) -> bool:
	var time_var : String
	var score_var : String
	var perfect_var : String
	#var best_time : float
	#var best_score : int
	#var best_is_perfect : bool
	
	match Main.game_mode:
		3:
			time_var = "match_time"
			score_var = "match_combo"
			perfect_var = "match_is_perfect"
		_:
			time_var = "time"
			score_var = "time_score"
			perfect_var = "time_is_perfect"
	
	for record in record_times_array:
		if record["grade"] == current_grade and record["unit"] == current_unit and record["page_num"] == current_page:
			#update if new time is faster
			if new_score > record[score_var] || (new_score == record[score_var] and new_time < record[time_var]):
					record[time_var] = new_time
					record[score_var] = new_score
					record[perfect_var] = is_perfect
					current_record = {"best_time": new_time, "best_score": new_score, "best_is_perfect": is_perfect}
					SAVE_MANAGER.save_cookie(record_times_array, times_path)
					return true #high score
			current_record = {"best_time": record[time_var], "best_score": record[score_var], "best_is_perfect": record[perfect_var]}
			return false
			
	#if no matching record, create one
	Main.add_record_time(current_grade, current_unit, current_page, new_time, new_score, is_perfect)
	SAVE_MANAGER.save_cookie(record_times_array, times_path)
	#print(Main.record_times_array)
	return true

func set_wait_time(new_wait_time : float):
	wait_time = new_wait_time
#NH2024 3 Stage activities + 1年生 = 10units, 2年生 = 7units, 3年生 = 6units
