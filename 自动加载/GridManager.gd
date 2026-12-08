extends Node2D

# 要批量生成的建造器场景
@export var builder_scene: PackedScene

# 网格的列数和行数
@export var columns: int = 20
@export var rows: int = 10

# 每个建造点之间的距离
@export var cell_size: Vector2 = Vector2(50, 50)

# 网格左上角（第一个格子左上角）的位置
@export var start_position: Vector2 = Vector2(15, 25)

var cell_occupants:Dictionary = {}

func _ready() -> void:
	generate_grid()

	call_deferred("register_existing_blockers")

func generate_grid() -> void:
	if builder_scene == null:
		return

	for y in range(rows):
		for x in range(columns):
			# 创建一个建造器实例
			var builder = builder_scene.instantiate()

			# 将建造器添加到场景中
			add_child(builder)
			var cell = Vector2i(x,y)

			# 计算建造器的位置
			builder.position = cell_to_local(cell)
			builder.setup(self,cell)
			
func cell_to_local(cell:Vector2i) -> Vector2:
	# +0.5 让建造器落在格子的“中心”，而不是左上角，
	# 这样建造框和障碍物占用的格子才能对齐。
	return start_position + Vector2(
		(cell.x + 0.5) * cell_size.x,
		(cell.y + 0.5) * cell_size.y
	)
	
func world_to_cell(world_position:Vector2)->Vector2i:
	var local_position = to_local(world_position)
	return Vector2i(
		roundi((local_position.x - start_position.x) / cell_size.x),
		roundi((local_position.y - start_position.y) / cell_size.y)
	)

func world_to_cell_floor(world_position: Vector2) -> Vector2i:
	var local_position = to_local(world_position)
	return Vector2i(
		floori((local_position.x - start_position.x) / cell_size.x),
		floori((local_position.y - start_position.y) / cell_size.y)
	)
	
func can_build(cell:Vector2i)->bool:
	if cell.x < 0 or cell.x >= columns:
		return false

	if cell.y < 0 or cell.y >= rows:
		return false

	return not cell_occupants.has(cell)
	
func occupy_cell(cell:Vector2i,occupant:Node)->bool:
	if not can_build(cell):
		return false
	cell_occupants[cell] = occupant
	return true
	
func release_cells(occupant: Node) -> void:

	var cells_to_remove: Array[Vector2i] = []

	for cell in cell_occupants:

		if cell_occupants[cell] == occupant:
			cells_to_remove.append(cell)

	for cell in cells_to_remove:
		cell_occupants.erase(cell)


# =========================
# 游戏开始时登记已有障碍物
# =========================

func register_existing_blockers() -> void:

	for blocker in get_tree().get_nodes_in_group("BuildBlockers"):

		if blocker.has_method("register_to_grid"):
			blocker.register_to_grid(self)
