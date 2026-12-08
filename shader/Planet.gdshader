
shader_type spatial;
render_mode specular_disabled;

// 原始地球颜色贴图
uniform sampler2D earth_texture : source_color;

// 整体颜色调整
uniform vec4 color_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

// 颜色亮度
uniform float brightness : hint_range(0.5, 2.0) = 1.1;

// 三段式明暗阈值
uniform float shadow_threshold : hint_range(0.0, 1.0) = 0.25;
uniform float light_threshold : hint_range(0.0, 1.0) = 0.65;

// 三档明暗颜色
uniform float shadow_strength : hint_range(0.0, 1.0) = 0.38;
uniform float middle_strength : hint_range(0.0, 1.0) = 0.72;
uniform float bright_strength : hint_range(0.0, 2.0) = 1.15;

void fragment() {
    // 读取原始地球贴图
    vec3 tex_color = texture(earth_texture, UV).rgb;

    // 保留原始贴图细节，并调整颜色
    ALBEDO = tex_color * color_tint.rgb * brightness;

    ROUGHNESS = 1.0;
    METALLIC = 0.0;
    SPECULAR = 0.0;
}

void light() {
    // 计算表面法线与光照方向的夹角
    float NdotL = max(dot(NORMAL, LIGHT), 0.0);

    // 将连续光照划分成三档
    float toon_light;

    if (NdotL < shadow_threshold) {
        toon_light = shadow_strength;
    }
    else if (NdotL < light_threshold) {
        toon_light = middle_strength;
    }
    else {
        toon_light = bright_strength;
    }

    // 输出卡通光照
    DIFFUSE_LIGHT += ALBEDO
        * LIGHT_COLOR
        * toon_light
        * ATTENUATION
        / PI;
}
