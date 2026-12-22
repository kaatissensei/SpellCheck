extends Node2D

var left_guess : int = 0
var right_guess : int = 0
var csvFile : FileAccess
var max_combo : int		#highest possible combo
var combo : int
var best_combo : int

func combo_up():
	update_combo(combo+1)
	
	if combo > best_combo:
		best_combo = combo

func reset_combo():
	update_combo(0)

func update_combo(new_combo: int):
	combo = new_combo
	
