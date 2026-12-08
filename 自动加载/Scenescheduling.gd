extends Node

var CurrentLevel
var current_level_id: int = 1

func sceneswich(sceneroute):
	get_tree().change_scene_to_file(sceneroute)
	pass
	
