extends Control

var selected_tower: Node2D

@onready var upgrade_sprite: AnimatedSprite2D = $UpgradeButton/AnimatedSprite2D
@onready var delete_sprite: AnimatedSprite2D = $DeleteButton/AnimatedSprite2D2



func _ready():
	visible = false
	$"MenuPanel/AnimatedSprite2D".play()
	
	$UpgradeButton.z_index = 1
	$DeleteButton.z_index = 1
	$MenuPanel.z_index = 0

func show_menu(tower: Node2D,center_position:Vector2):
	if GodOfGame.CurrentBuilder != null:
		return

	selected_tower = tower

	# 记录当前炮塔所属的建造器
	GodOfGame.CurrentBuilder = tower.get_parent()

	# 显示菜单并定位到炮塔中心
	visible = true
	global_position = center_position - size / 2
	
	upgrade_sprite.stop()
	delete_sprite.stop()

	upgrade_sprite.frame = 0
	delete_sprite.frame = 0

	upgrade_sprite.play("Upgrade")
	delete_sprite.play("Delete")
	
func close_menu():
	visible = false
	selected_tower = null
	GodOfGame.CurrentBuilder = null
	
func _on_menu_panel_gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		close_menu()

func _unhandled_input(event):
	if not visible:
		return

	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		close_menu()


func _on_delete_button_pressed():
	if selected_tower != null and is_instance_valid(selected_tower):
		var builder = selected_tower.get_parent().get_parent()

		builder.BuildableOrNot = true
		builder.get_node("NinePatchRect").visible = true
		builder.get_node("选单").visible = false

		selected_tower.queue_free()

	close_menu()
	
func _on_upgrade_button_pressed():

	if selected_tower == null:
		return

	if not is_instance_valid(selected_tower):
		return

	if selected_tower.has_method("UpgradeTower"):
		selected_tower.UpgradeTower()

	close_menu()
