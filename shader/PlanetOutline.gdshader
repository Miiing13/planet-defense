
shader_type spatial;

render_mode unshaded, cull_front;

// 描边颜色
uniform vec4 outline_color : source_color = vec4(0.015, 0.02, 0.04, 1.0);

// 描边宽度
uniform float outline_width : hint_range(0.001, 0.1) = 0.025;

void vertex() {
    // 沿着顶点法线向外扩张
    VERTEX += NORMAL * outline_width;
}

void fragment() {
    // 纯黑色描边
    ALBEDO = outline_color.rgb;
}
