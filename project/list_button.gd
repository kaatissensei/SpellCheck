extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_btn_text(new_text: String):
	$ListButton.text = new_text

func check_for_records(list : Array[Vocab]) -> void:
	if list.is_empty():
		return
	
	var grade : int =  list[0].grade_num
	var unit : String = list[0].unit.substr(0, 3).replace("-", "").replace("(", "")
	var page_num : int = list[0].page_num
	var time_string : String
	
	var time_var : String
	var perfect_var : String
	
	if Main.game_mode == 1 or Main.game_mode == 3:
		match Main.game_mode:
			1: #time
				time_var = "time"
				perfect_var = "time_is_perfect"
			3:
				time_var = "match_time"
				perfect_var = "match_is_perfect"
			_:
				return
		
		#Check for record times
		for record in Main.record_times_array:
			if record.get("grade") == grade and record.get("unit") == unit and record.get("page_num") == page_num:
				var txt = $ListButton.text
				var best_time : float = record.get(time_var, 0)
				var is_perfect : bool = record.get(perfect_var, false)
				if best_time > 0 and is_perfect:
					$ListButton.text = "\n" + txt
					$BestTime.visible = true
					time_string = Main.TIMER_DISPLAY._format_seconds(record[time_var])
					$BestTime/BestTimeBtn.text = "%s" % time_string
				
