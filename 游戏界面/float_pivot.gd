
extends Node3D

# 上下浮动的幅度
@export var float_height: float = 0.1

# 浮动速度
@export var float_speed: float = 1.5

# 记录初始位置
var start_position: Vector3

# 时间累计
var time_passed: float = 0.0


func _ready():
	start_position = position


func _process(delta):
	time_passed += delta

	# 上下浮动
	position.y = start_position.y + sin(time_passed * float_speed) * float_height
