extends Button


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func check_for_records(list : Array[Vocab]) -> void:
	var grade : int =  list[0].grade_num
	var unit : String = list[0].unit.substr(0, 3).replace("-", "").replace("(", "")
	var page_num : int = list[0].page_num
	var time_string : String

	var perfect_var : String
	
	if Main.game_mode == 1 or Main.game_mode == 3:
		match Main.game_mode:
			1: #time
				perfect_var = "time_is_perfect"
			3:
				perfect_var = "match_is_perfect"
		
		#Check for record times
		for record in Main.record_times_array:
			if record["grade"] == grade and record["unit"] == unit and record["page_num"] == page_num and record["time"] > 0 and record[perfect_var]:
				var txt = text
				text = "\n" + txt
				$BestTime.visible = true
				time_string = Main.TIMER_DISPLAY._format_seconds(record["time"])
				$BestTime.text = "%s" % time_string
				
