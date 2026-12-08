extends Node3D


@export var level_id: int = 1
@export_file("*.tscn") var scene_path:String
@onready var area: Area3D = $Area3D
@onready var prompt: AnimatedSprite3D = $Prompt
@onready var outline: Sprite3D = $Prompt/Outline

func _ready():
	area.input_ray_pickable = true
	
	area.mouse_entered.connect(_on_mouse_entered)
	area.mouse_exited.connect(_on_mouse_exited)
	
	area.input_event.connect(_on_input_event)
	
	update_level_state()
	
	prompt.animation_finished.connect(
		_on_animation_finished
	)
	outline.visible=false
	
func update_level_state():
	if not GameProgress.is_level_unlocked(level_id):
		visible = false
		return
		
	visible = true
	if GameProgress.is_level_completed(level_id):
		play_completed()
	elif GameProgress.newly_unlocked_level == level_id:
		# 刚解锁的新关卡：先不播放 unlocked 待机动画，
		# 等场景播放完 ExcalamationBack 庆祝动画后再切回
		visible=false
		pass
	else:
		visible=true
		play_unlocked()
			
func play_unlock_animation():

	if GameProgress.is_level_completed(level_id):
		return

	visible = true

	prompt.play("ExcalamationBack")
	
func play_unlocked():

	prompt.play("unlocked")
	
	
func play_completed():

	prompt.play("completed")
	prompt.set_frame_and_progress(0, 0.0)
	prompt.stop()
	
func _on_animation_finished():

	if prompt.animation == "ExcalamationBack":

		# 解锁动画结束后进入待机状态
		play_unlocked()
	
func _on_mouse_entered():
	pass
	
func _on_mouse_exited():
	pass
	
func _on_input_event(
	_camera: Camera3D,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
):

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:

				# 未解锁不能进入
				if not GameProgress.is_level_unlocked(level_id):
					return

				# 进入对应关卡
				if scene_path != "":
					get_tree().change_scene_to_file(scene_path)


func _on_area_3d_mouse_entered() -> void:
	get_parent().set_level_hovering(true)
	outline.visible=true


func _on_area_3d_mouse_exited() -> void:
	get_parent().set_level_hovering(false)
	outline.visible=false
