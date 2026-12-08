extends Node

var max_unlocked_level: int = 1
var newly_unlocked_level: int = 0
var completed_levels: Array = []

const SAVE_PATH = "user://game_progress.cfg"

func _ready():
	load_progress()
	reset_progress()
func is_level_unlocked(level_id:int) -> bool:
	return level_id <= max_unlocked_level
	
func is_level_completed(level_id: int) -> bool:
	return completed_levels.has(level_id)
	
func complete_level(level_id: int):
	if not completed_levels.has(level_id):
		completed_levels.append(level_id)
	var next_level = level_id + 1

	if next_level > max_unlocked_level:
		max_unlocked_level = next_level
		newly_unlocked_level = next_level

	save_progress()

func load_progress():
	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)

	if error == OK:
		max_unlocked_level = config.get_value(
			"Progress", "max_unlocked_level", 1
		)

		newly_unlocked_level = config.get_value(
			"Progress", "newly_unlocked_level", 0
		)
		completed_levels = config.get_value(
			"Progress","completed_levels",[]
			)
	else:
		# 首次启动：第 1 关作为初始解锁，进入选关时播放一次解锁动画
		newly_unlocked_level = 1

func save_progress():
	var config = ConfigFile.new()

	config.set_value(
		"Progress", "max_unlocked_level", max_unlocked_level
	)

	config.set_value(
		"Progress", "newly_unlocked_level", newly_unlocked_level
	)
	config.set_value(
		"Progress","completed_levels",completed_levels
	)

	config.save(SAVE_PATH)
	
func consume_new_unlock() -> int:
	var result = newly_unlocked_level

	newly_unlocked_level = 0
	save_progress()

	return result

func reset_progress():
	# 重置为全新游戏状态（第 1 关作为初始解锁）
	max_unlocked_level = 1
	newly_unlocked_level = 1
	completed_levels = []
	save_progress()
