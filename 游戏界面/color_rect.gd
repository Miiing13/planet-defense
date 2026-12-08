extends ColorRect


func RedFlash():
	var tween = create_tween()

	material.set_shader_parameter("hit_flash", 0.3)

	tween.tween_method(
		func(value):
			material.set_shader_parameter("hit_flash", value),
		0.3,
		0.0,
		0.3
	)
