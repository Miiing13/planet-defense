extends Node3D

@export var rotate_speed: float = 0.15
@export var drag_sensitivity: float = 0.005
@export var max_vertical_angle: float = 80.0

var is_planet_hovering: bool = false
var is_level_hovering: bool = false
var is_dragging: bool = false
var can_auto_rotate: bool = true


func _ready():
	var mouse_area = get_parent().get_node("PlanetMouseArea")

	mouse_area.mouse_entered.connect(_on_mouse_entered)
	mouse_area.mouse_exited.connect(_on_mouse_exited)
	mouse_area.input_event.connect(_on_mouse_input_event)


func _process(delta):
	# 鼠标没有悬停时自动旋转
	if not is_planet_hovering and not is_level_hovering and not is_dragging and can_auto_rotate:
		rotate_y(rotate_speed * delta)

func set_level_hovering(value: bool):
	is_level_hovering = value

func _on_mouse_entered():
	is_planet_hovering = true


func _on_mouse_exited():
	is_planet_hovering = false


func _on_mouse_input_event(
	_camera: Camera3D,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			is_dragging = event.pressed


func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed:
				is_dragging = false

	if event is InputEventMouseMotion and is_dragging:
		# 左右拖拽
		rotate_y(+event.relative.x * drag_sensitivity)

		# 上下拖拽
		var new_x = rotation_degrees.x + event.relative.y * rad_to_deg(drag_sensitivity)

		new_x = clamp(
			new_x,
			-max_vertical_angle,
			max_vertical_angle
		)

		rotation_degrees.x = new_x

# 让指定关卡转到摄像机正面
func focus_level_point(level_point: Node3D, camera: Camera3D):
	can_auto_rotate = false

	# 获取关卡入口相对于星球中心的方向
	var point_direction = level_point.global_position - global_position

	# 获取摄像机相对于星球中心的方向
	var camera_direction = camera.global_position - global_position

	# 忽略高度，只计算水平方向
	point_direction.y = 0
	camera_direction.y = 0

	point_direction = point_direction.normalized()
	camera_direction = camera_direction.normalized()

	# 计算需要旋转的角度
	var angle = point_direction.signed_angle_to(
		camera_direction,
		Vector3.UP
	)

	# 平滑旋转到目标角度
	var tween = create_tween()
	tween.tween_property(
		self,
		"rotation:y",
		rotation.y + angle,
		2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 等待旋转结束
	await tween.finished

	# 播放关卡解锁动画，并等待动画结束
	await level_point.play_unlock_animation()

	# 动画结束后停留两秒
	await get_tree().create_timer(2.0).timeout

	# 恢复自动旋转
	can_auto_rotate = true
	
	
