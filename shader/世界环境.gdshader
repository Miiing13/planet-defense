
shader_type canvas_item;

// 星星密度
uniform float star_density : hint_range(10.0, 200.0) = 10.0;

// 星星大小
uniform float star_size : hint_range(0.01, 0.5) = 0.05;

// 闪烁速度
uniform float twinkle_speed : hint_range(0.1, 5.0) = 1.5;

// 星星亮度
uniform float brightness : hint_range(0.1, 3.0) = 1.3;

// 背景颜色
uniform vec4 background_color : source_color =
	vec4(0.005, 0.008, 0.03, 1.0);


float random(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}


void fragment() {

	// UV 坐标
	vec2 uv = UV;

	// 根据密度划分网格
	vec2 grid = uv * star_density;

	// 当前网格编号
	vec2 cell = floor(grid);

	// 网格内部坐标
	vec2 local_uv = fract(grid);

	// 随机生成星星位置
	vec2 star_pos = vec2(
		random(cell),
		random(cell + 10.0)
	);

	// 计算距离
	float dist = distance(local_uv, star_pos);

	// 星星形状
	float star = smoothstep(
		star_size,
		0.0,
		dist
	);

	// 每颗星星拥有不同的闪烁速度
	float speed = mix(
		0.1,
		2.0,
		random(cell + 20.0)
	);

	// 每颗星星拥有不同的闪烁相位
	float phase = random(cell + 30.0) * 6.28318;

	// 闪烁动画
	float twinkle = 0.5 + 0.5 * sin(
		TIME * twinkle_speed * speed + phase
	);

// 随机选择星星颜色
float color_random = random(cell + 50.0);

vec3 star_color;

if (color_random < 0.20) {
	// 蓝白色
	star_color = vec3(0.65, 0.80, 1.0);
}
else if (color_random < 0.40) {
	// 淡紫色
	star_color = vec3(0.75, 0.55, 1.0);
}


// 星星最终亮度
float final_star = star * twinkle * brightness;

// 混合背景与星星
vec3 color = background_color.rgb
	+ star_color * final_star;

COLOR = vec4(color, 1.0);

	COLOR = vec4(color, 1.0);
}
