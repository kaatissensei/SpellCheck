extends Control
var current_combo : int
var final_time : float

func _ready() -> void:
	%CardContainer.show_results.connect(show_results)

func show_results():
	var timer_display : Control = Main.TIMER_DISPLAY
	visible = true
	timer_display._stop_stopwatch()
	timer_display.visible = false
	final_time = timer_display.get_elapsed_time()
	var final_time_formatted = timer_display._format_seconds(final_time,true)
	Main.submit_time(final_time, Match.combo, Match.combo == Match.max_combo)

	#Change to perfect, amazing, etc.
	$Scores/ThisTime/Combo.text = str(Match.max_combo)
	$Scores/ThisTime/Time.text = final_time_formatted
	
	
	var best_time : String
	var best_score : String
	if Main.current_record:
		best_time = timer_display._format_seconds(Main.current_record["best_time"], true)
		best_score = str(Main.current_record["best_score"])
	else:
		best_time = final_time_formatted
		best_score = str(Match.combo)
	
	$Scores/Record/Combo.text = best_score
	$Scores/Record/Time.text = best_time
	
	
	
	
