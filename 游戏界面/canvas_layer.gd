extends CanvasLayer

@onready var MessageLabel: Label = $Control/MessageLabel


func _ready():
	MessageLabel.visible = false


# 显示一条带动画的提示
func ShowMessage(message: String, hold_time: float = 0.5):
	MessageLabel.text = message
	MessageLabel.visible = true

	MessageLabel.scale = Vector2(0.7, 0.7)
	MessageLabel.modulate.a = 0.0

	# 淡入，同时放大
	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		MessageLabel,
		"modulate:a",
		1.0,
		0.2
	)

	tween.tween_property(
		MessageLabel,
		"scale",
		Vector2.ONE,
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await tween.finished

	# 停留
	await get_tree().create_timer(hold_time).timeout

	# 淡出
	tween = create_tween()
	tween.tween_property(
		MessageLabel,
		"modulate:a",
		0.0,
		0.25
	)

	await tween.finished
	MessageLabel.visible = false


# 开局倒计时
func PlayCountdown():
	await get_tree().create_timer(1.0).timeout
	await ShowMessage("The Invaders are About to Land！", 1.5)
	for number in ["3", "2", "1"]:
		await ShowMessage(number, 0.45)

	await ShowMessage("Start！", 0.7)
