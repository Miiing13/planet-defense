extends Node2D

# 占用的矩形区域（屏幕像素，以本节点原点为中心）。
# 手动调整到刚好盖住障碍物的画面即可。
@export var custom_size: Vector2 = Vector2(50, 50)

var grid_manager: Node2D


func _ready() -> void:
	add_to_group("BuildBlockers")


func register_to_grid(manager: Node2D) -> void:
	grid_manager = manager

	if custom_size.x <= 0.0 or custom_size.y <= 0.0:
		return

	var rect := Rect2(global_position - custom_size * 0.5, custom_size)
	var min_cell: Vector2i = grid_manager.world_to_cell_floor(rect.position)
	var max_cell: Vector2i = grid_manager.world_to_cell_floor(rect.end - Vector2(0.001, 0.001))

	for y in range(min_cell.y, max_cell.y + 1):
		for x in range(min_cell.x, max_cell.x + 1):
			var cell := Vector2i(x, y)
			if not grid_manager.occupy_cell(cell, self):
				push_warning("障碍物占用了已被占用的格子：" + str(cell))


func unregister_from_grid() -> void:
	if grid_manager == null:
		return
	grid_manager.release_cells(self)
